#!/usr/bin/env python3
"""libcdssdk.so / GS(0x1297e4) 的 Unicorn 模拟器 —— 第 2 版：
   TLS 处理 + PLT 桩 + 调用计数，目标是把函数跑通并记录所有库调用。
"""
import struct, sys, json, os
from unicorn import *
from unicorn.arm64_const import *
from capstone import *

BASE = "/Users/test/Downloads/vmp-research-dsh/work/coupang/libs_all/lib/arm64-v8a"
SO = os.path.join(BASE, "libcdssdk.so")
TARGET_OFF = 0x1297e4
BIAS = 0x10000000      # 加载基址（原 ELF vaddr 从 0 开始，映射 0 页不可靠）

STACK, STACK_SZ = 0x2000_0000, 0x100000
HEAP, HEAP_SZ = 0x3000_0000, 0x800000
TLS_BASE = 0x3F00_0000
STUB_BASE = 0x4000_0000          # libc 桩：每个 16 字节
STUB_STEP = 0x10
JNI_STUB_BASE = 0x4100_0000      # JNIEnv 函数表桩：每个 16 字节
JNI_STUB_STEP = 0x10
JNI_ENV_MEM = 0x4200_0000        # env 结构 + 函数表
JSTR_MEM = 0x4300_0000           # 假 jstring 对象区

# 标准 JNINativeInterface 里我们要用到的索引
JNI_NAMES = {
    4: "GetVersion", 6: "FindClass", 21: "NewGlobalRef", 23: "DeleteLocalRef",
    31: "GetObjectClass", 33: "GetMethodID", 34: "CallObjectMethod",
    94: "GetFieldID", 100: "GetIntField", 101: "SetIntField",
    113: "GetStaticFieldID", 114: "GetStaticObjectField",
    116: "GetStaticIntField", 117: "SetStaticIntField",
    121: "GetStaticMethodID", 122: "CallStaticObjectMethod",
    123: "CallStaticObjectMethodV", 124: "CallStaticObjectMethodA",
    163: "NewString", 164: "GetStringLength", 165: "GetStringChars",
    167: "NewStringUTF", 168: "GetStringUTFLength", 169: "GetStringUTFChars",
    170: "ReleaseStringUTFChars", 215: "RegisterNatives",
    228: "GetJavaVM", 232: "GetStringRegion", 233: "GetStringUTFRegion",
}


class ELF:
    def __init__(self, path):
        self.d = open(path, 'rb').read()
        d = self.d
        assert d[:4] == b'\x7fELF'
        self.machine = struct.unpack_from('<H', d, 0x12)[0]
        self.phoff, = struct.unpack_from('<Q', d, 0x20)
        self.shoff, = struct.unpack_from('<Q', d, 0x28)
        self.phentsize, self.phnum = struct.unpack_from('<HH', d, 0x36)
        self.shentsize, self.shnum, self.shstrndx = struct.unpack_from('<HHH', d, 0x3A)
        self.loads, self.relas, self.plt_relas = [], [], []
        self._parse()

    def _parse(self):
        d = self.d
        for i in range(self.phnum):
            o = self.phoff + i * self.phentsize
            p_type, p_flags = struct.unpack_from('<II', d, o)
            off, va, pa, fsz, msz, align = struct.unpack_from('<QQQQQQ', d, o + 8)
            if p_type == 1:
                self.loads.append(dict(off=off, vaddr=va, filesz=fsz, memsz=msz))
        shdrs = []
        for i in range(self.shnum):
            o = self.shoff + i * self.shentsize
            nm, typ, fl, addr, off, size, link, info, align, entsize = struct.unpack_from('<IIQQQQIIQQ', d, o)
            shdrs.append(dict(nameidx=nm, typ=typ, addr=addr, off=off, size=size))
        self.shstr = shdrs[self.shstrndx]
        names = {}
        for i, sh in enumerate(shdrs):
            st = self.shstr['off'] + sh['nameidx']
            names[d[st:d.index(b'\0', st)].decode()] = i
        self.names = names
        self.dynsym = shdrs[names['.dynsym']]
        ds = shdrs[names['.dynstr']]
        self.dynstr = d[ds['off']: ds['off'] + ds['size']]
        for sec in ('.rela.dyn', '.rela.plt'):
            s = shdrs[names[sec]]
            out = self.relas if sec == '.rela.dyn' else self.plt_relas
            for i in range(s['size'] // 24):
                o = s['off'] + i * 24
                r_off, r_info, r_add = struct.unpack_from('<QQq', d, o)
                out.append((r_off, r_info & 0xffffffff, r_info >> 32, r_add))

    def sym_name(self, idx):
        o = self.dynsym['off'] + idx * 24
        st_name, = struct.unpack_from('<I', self.d, o)
        return self.dynstr[st_name:self.dynstr.index(b'\0', st_name)].decode()


def build():
    elf = ELF(SO)
    mu = Uc(UC_ARCH_ARM64, UC_MODE_ARM)
    for l in elf.loads:
        start = (BIAS + l['vaddr']) & ~0xfff
        end = (BIAS + l['vaddr'] + l['memsz'] + 0xfff) & ~0xfff
        mu.mem_map(start, end - start)
        mu.mem_write(BIAS + l['vaddr'], elf.d[l['off']:l['off'] + l['filesz']])
    for a, s in ((STACK, STACK_SZ), (HEAP, HEAP_SZ), (TLS_BASE, 0x1000),
                 (STUB_BASE, 0x20000), (JNI_STUB_BASE, 0x20000),
                 (JNI_ENV_MEM, 0x20000), (JSTR_MEM, 0x100000)):
        mu.mem_map(a, s)
    mu.reg_write(UC_ARM64_REG_SP, STACK + STACK_SZ - 0x1000)

    # 相对重定位
    for r_off, r_type, r_sym, r_add in elf.relas:
        if r_type == 1027:
            val = (BIAS + r_add) & 0xffffffffffffffff
            mu.mem_write(BIAS + r_off, struct.pack('<Q', val))

    # PLT 桩：GOT 槽指向唯一桩地址
    imports = {}
    sym2stub = {}
    for i, (r_off, r_type, r_sym, r_add) in enumerate(elf.plt_relas):
        if r_type != 1026:
            continue
        name = elf.sym_name(r_sym)
        addr = STUB_BASE + i * STUB_STEP
        imports[addr] = name
        sym2stub[name] = addr
        mu.mem_write(addr, b'\xc0\x03\x5f\xd6')          # ret
        mu.mem_write(BIAS + r_off, struct.pack('<Q', addr))

    # 为所有未在 PLT 中出现的导入符号补桩（这些库是 -fno-plt 风格，直接走 GOT）
    next_slot = [len(elf.plt_relas)]
    def stub_for(name):
        if name in sym2stub:
            return sym2stub[name]
        a = STUB_BASE + next_slot[0] * STUB_STEP
        next_slot[0] += 1
        sym2stub[name] = a
        imports[a] = name
        mu.mem_write(a, b'\xc0\x03\x5f\xd6')
        return a

    # GLOB_DAT / ABS64：把函数指针槽也解析到桩（否则 obfuscated call 会算出野地址）
    n_glob = 0
    for r_off, r_type, r_sym, r_add in elf.relas:
        if r_type in (1025, 257):
            name = elf.sym_name(r_sym)
            tgt = stub_for(name)
            n_glob += 1
            mu.mem_write(BIAS + r_off, struct.pack('<Q', (tgt + r_add) & 0xffffffffffffffff))
    print(f"GLOB_DAT 解析: {n_glob} 个")

    # JNIEnv：env -> 函数表；函数表每个槽指向唯一桩
    jni_tbl = JNI_ENV_MEM + 0x100
    mu.mem_write(JNI_ENV_MEM, struct.pack('<Q', jni_tbl))
    for i in range(240):
        mu.mem_write(jni_tbl + i * 8, struct.pack('<Q', JNI_STUB_BASE + i * JNI_STUB_STEP))
        mu.mem_write(JNI_STUB_BASE + i * JNI_STUB_STEP, b'\xc0\x03\x5f\xd6')
    return mu, elf, imports, jni_tbl


def main():
    mu, elf, imports, jni_tbl = build()
    print(f"PLT 桩: {len(imports)} 个 | JNI 表: 240 槽")
    calls = []
    md = Cs(CS_ARCH_ARM64, CS_MODE_ARM)

    def rd_str(p, n=256):
        try:
            out = bytearray()
            for i in range(n):
                c = mu.mem_read(p + i, 1)[0]
                if c == 0:
                    break
                out.append(c)
            return out.decode('utf-8', 'replace')
        except UcError:
            return "<unmapped>"

    class Bump:
        def __init__(self, base, size):
            self.p = base + 0x1000
            self.end = base + size - 0x1000
        def bump(self, n):
            n = (n + 15) & ~15
            if self.p + n > self.end:
                raise RuntimeError("heap exhausted")
            r = self.p
            self.p += n
            return r
    alloc = Bump(HEAP, HEAP_SZ)

    def on_stub(uc, addr, size, user):
        name = imports.get(addr, "?")
        a0, a1, a2 = (uc.reg_read(r) for r in (UC_ARM64_REG_X0, UC_ARM64_REG_X1, UC_ARM64_REG_X2))
        info = {"fn": name, "x0": a0, "x1": a1, "x2": a2}
        ret = 0
        if name in ("strlen", "strnlen"):
            ret = len(rd_str(a0, 4096))
        elif name in ("malloc", "calloc", "realloc"):
            sz = a0 if name != "realloc" else a1
            sz = max(sz, 16)
            ret = alloc.bump(sz)
        elif name == "memcpy":
            try:
                mu.mem_write(a0, bytes(mu.mem_read(a1, a2)))
            except UcError:
                pass
            ret = a0
        elif name == "memset":
            try:
                mu.mem_write(a0, bytes([a2 & 0xff]) * a1)
            except UcError:
                pass
            ret = a0
        elif name in ("strcmp", "strncmp"):
            s1, s2 = rd_str(a0), rd_str(a1)
            ret = 0 if s1 == s2 else (1 if s1 > s2 else -1)
            if name == "strncmp" and a2:
                s1, s2 = s1[:a2], s2[:a2]
                ret = 0 if s1 == s2 else (1 if s1 > s2 else -1)
        elif name == "clock_gettime":
            try:
                mu.mem_write(a1, struct.pack('<qq', 1795596086, 0))
            except UcError:
                pass
        elif name == "arc4random":
            ret = 0x12345678
        calls.append(info)
        uc.reg_write(UC_ARM64_REG_X0, ret & 0xffffffffffffffff)
        uc.reg_write(UC_ARM64_REG_PC, uc.reg_read(UC_ARM64_REG_X30))

    mu.hook_add(UC_HOOK_CODE, on_stub, begin=STUB_BASE, end=STUB_BASE + 0x20000)

    jni_calls = []
    def on_jni(uc, addr, size, user):
        idx = (addr - JNI_STUB_BASE) // JNI_STUB_STEP
        name = JNI_NAMES.get(idx, f"jni_{idx}")
        a = [uc.reg_read(UC_ARM64_REG_X0 + i) for i in range(7)]
        jni_calls.append({"idx": idx, "name": name, "args": a})
        ret = 0
        if name == "GetVersion":
            ret = 0x00010006
        elif name == "NewStringUTF":
            ret = JSTR_MEM + 0x80000 + len(jni_calls) * 0x100
        elif name == "GetStringUTFChars":
            ret = a[1] if a[1] else 0
        elif name in ("GetStringLength", "GetStringUTFLength"):
            ret = 32
        uc.reg_write(UC_ARM64_REG_X0, ret)
        uc.reg_write(UC_ARM64_REG_PC, uc.reg_read(UC_ARM64_REG_X30))
    mu.hook_add(UC_HOOK_CODE, on_jni, begin=JNI_STUB_BASE, end=JNI_STUB_BASE + 0x20000)

    # TLS：全局拦截 `mrs xN, tpidr_el0`，给一个可读 TLS 块并跳过该指令
    MASK_MRS_TPIDR = 0xFFFFFFE0
    VAL_MRS_TPIDR = 0xD53BD040
    tls_hits = []
    def on_tls(uc, addr, size, user):
        try:
            w = struct.unpack('<I', uc.mem_read(addr, 4))[0]
        except UcError:
            return
        if (w & MASK_MRS_TPIDR) == VAL_MRS_TPIDR:
            rt = w & 0x1f
            uc.reg_write(UC_ARM64_REG_X0 + rt, TLS_BASE)
            uc.reg_write(UC_ARM64_REG_PC, addr + 4)
            tls_hits.append(hex(addr))
    mu.hook_add(UC_HOOK_CODE, on_tls)

    # 计数执行，遇到未知指令/未映射就停
    step = [0]
    last = [0]
    def on_any(uc, addr, size, user):
        step[0] += 1
        last[0] = addr
    mu.hook_add(UC_HOOK_CODE, on_any)

    for reg, val in ((UC_ARM64_REG_X0, JNI_ENV_MEM), (UC_ARM64_REG_X1, 0),
                     (UC_ARM64_REG_X2, JSTR_MEM + 0x1000),
                     (UC_ARM64_REG_X3, JSTR_MEM + 0x2000),
                     (UC_ARM64_REG_X4, 1795596086985),
                     (UC_ARM64_REG_X5, 1),
                     (UC_ARM64_REG_X6, JSTR_MEM + 0x3000)):
        mu.reg_write(reg, val)
    mu.mem_write(JSTR_MEM + 0x1000, b"/modular/v1/pages/32/home/main\x00")
    mu.mem_write(JSTR_MEM + 0x2000, b"c1=1&c2=1.0.1&c3=1795596086985\x00")
    mu.mem_write(JSTR_MEM + 0x3000, b"1.0.0\x00")

    err = None
    try:
        mu.emu_start(BIAS + TARGET_OFF, 0xFFFF0000, count=200000)
    except UcError as e:
        err = e
    print(f"\n执行 {step[0]} 条指令，最后 hook {last[0]:#x}，出错时 PC={mu.reg_read(UC_ARM64_REG_PC):#x}，错误: {err}")
    print(f"库调用 {len(calls)} 次：")
    for c in calls[:40]:
        print(f"   {c['fn']:24} x0={c['x0']:#x} x1={c['x1']:#x} x2={c['x2']:#x}")
    # 落盘
    json.dump(calls, open("calls.json", "w"), indent=1)
    print(f"\nTLS 拦截 {len(tls_hits)} 处")
    print(f"JNI 调用 {len(jni_calls)} 次（按序）：")
    for j in jni_calls[:60]:
        print(f"   [{j['idx']:3}] {j['name']:26} x1={j['args'][1]:#x} x2={j['args'][2]:#x} x3={j['args'][3]:#x}")
    json.dump(jni_calls, open("jni.json", "w"), indent=1)


if __name__ == '__main__':
    main()
