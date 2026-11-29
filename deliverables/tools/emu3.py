#!/usr/bin/env python3
"""libcdssdk.so / GS(0x1297e4) 模拟器 v3
   目标：把 JCA 回调真正跑起来，并把运行时解密出来的类名/方法名/签名全部抓出来。
"""
import struct, json, os, re
from unicorn import *
from unicorn.arm64_const import *

BASE = "/Users/test/Downloads/vmp-research-dsh/work/coupang/libs_all/lib/arm64-v8a"
SO = os.path.join(BASE, "libcdssdk.so")
TARGET_OFF = 0x1297e4
BIAS = 0x10000000

STACK, STACK_SZ = 0x2000_0000, 0x100000
HEAP, HEAP_SZ = 0x3000_0000, 0x800000
TLS_BASE = 0x3F00_0000
STUB_BASE = 0x4000_0000
STUB_STEP = 0x10
JNI_STUB_BASE = 0x4100_0000
JNI_STUB_STEP = 0x10
JNI_ENV_MEM = 0x4200_0000
JSTR_MEM = 0x4300_0000
JAVA_VM = 0x4400_0000          # JavaVM 结构 + JNIInvokeInterface 表
VM_STUB = 0x4410_0000          # GetEnv 等桩
ONLOAD_OFF = 0x136d30


class ELF:
    def __init__(self, path):
        self.d = open(path, 'rb').read()
        d = self.d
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
            p_type, _ = struct.unpack_from('<II', d, o)
            off, va, pa, fsz, msz, _ = struct.unpack_from('<QQQQQQ', d, o + 8)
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
        self.dynsym = shdrs[names['.dynsym']]
        ds = shdrs[names['.dynstr']]
        self.dynstr = d[ds['off']: ds['off'] + ds['size']]
        for sec, out in (('.rela.dyn', self.relas), ('.rela.plt', self.plt_relas)):
            s = shdrs[names[sec]]
            for i in range(s['size'] // 24):
                o = s['off'] + i * 24
                r_off, r_info, r_add = struct.unpack_from('<QQq', d, o)
                out.append((r_off, r_info & 0xffffffff, r_info >> 32, r_add))

    def sym_name(self, idx):
        o = self.dynsym['off'] + idx * 24
        st_name, = struct.unpack_from('<I', self.d, o)
        return self.dynstr[st_name:self.dynstr.index(b'\0', st_name)].decode()


PRINTABLE = re.compile(rb'^[\x20-\x7e]{3,120}$')


class Emu:
    def __init__(self):
        self.elf = ELF(SO)
        self.mu = Uc(UC_ARCH_ARM64, UC_MODE_ARM)
        self.imports = {}
        self.sym2stub = {}
        self.stub_next = 0
        self.heap_p = HEAP + 0x1000
        self.lib_calls = []
        self.jni_calls = []
        self.strings_seen = []
        self.mids = {}          # fake method id -> (name, sig)
        self.classes = {}       # fake class -> name
        self.objs = {}          # fake handle -> dict(kind=..., data=..., ptr=...)
        self.next_obj = 0x6000_0000
        self._map()
        self._reloc()
        self._stubs()
        self._hooks()

    # ---------- 装载 ----------
    def _map(self):
        mu = self.mu
        for l in self.elf.loads:
            start = (BIAS + l['vaddr']) & ~0xfff
            end = (BIAS + l['vaddr'] + l['memsz'] + 0xfff) & ~0xfff
            mu.mem_map(start, end - start)
            mu.mem_write(BIAS + l['vaddr'], self.elf.d[l['off']:l['off'] + l['filesz']])
        for a, s in ((STACK, STACK_SZ), (HEAP, HEAP_SZ), (TLS_BASE, 0x1000),
                     (STUB_BASE, 0x40000), (JNI_STUB_BASE, 0x20000),
                     (JNI_ENV_MEM, 0x20000), (JSTR_MEM, 0x200000),
                     (JAVA_VM, 0x20000), (VM_STUB, 0x10000)):
            mu.mem_map(a, s)
        mu.reg_write(UC_ARM64_REG_SP, STACK + STACK_SZ - 0x1000)

    def _reloc(self):
        for r_off, r_type, r_sym, r_add in self.elf.relas:
            if r_type == 1027:
                self.mu.mem_write(BIAS + r_off, struct.pack('<Q', (BIAS + r_add) & 0xffffffffffffffff))

    def _stub_for(self, name):
        if name in self.sym2stub:
            return self.sym2stub[name]
        a = STUB_BASE + self.stub_next * STUB_STEP
        self.stub_next += 1
        self.sym2stub[name] = a
        self.imports[a] = name
        self.mu.mem_write(a, b'\xc0\x03\x5f\xd6')
        return a

    def _stubs(self):
        mu = self.mu
        for r_off, r_type, r_sym, r_add in self.elf.plt_relas:
            if r_type != 1026:
                continue
            a = self._stub_for(self.elf.sym_name(r_sym))
            mu.mem_write(BIAS + r_off, struct.pack('<Q', a))
        n = 0
        for r_off, r_type, r_sym, r_add in self.elf.relas:
            if r_type in (1025, 257):
                a = self._stub_for(self.elf.sym_name(r_sym))
                mu.mem_write(BIAS + r_off, struct.pack('<Q', (a + r_add) & 0xffffffffffffffff))
                n += 1
        # JNIEnv 表
        tbl = JNI_ENV_MEM + 0x100
        mu.mem_write(JNI_ENV_MEM, struct.pack('<Q', tbl))
        for i in range(240):
            a = JNI_STUB_BASE + i * JNI_STUB_STEP
            mu.mem_write(tbl + i * 8, struct.pack('<Q', a))
            mu.mem_write(a, b'\xc0\x03\x5f\xd6')
        # JavaVM：vm -> JNIInvokeInterface，槽 6 = GetEnv
        vmtbl = JAVA_VM + 0x100
        mu.mem_write(JAVA_VM, struct.pack('<Q', vmtbl))
        for i in range(8):
            a = VM_STUB + i * 0x10
            mu.mem_write(vmtbl + i * 8, struct.pack('<Q', a))
            mu.mem_write(a, b'\xc0\x03\x5f\xd6')
        self.glob_count = n

    # ---------- 工具 ----------
    def cstr(self, p, n=200):
        if not p:
            return None
        try:
            raw = bytes(self.mu.mem_read(p, n))
        except UcError:
            return None
        s = raw.split(b'\0')[0]
        if len(s) < 3:
            return None
        return s.decode('utf-8', 'replace') if PRINTABLE.match(s) else None

    def alloc(self, n):
        n = (n + 15) & ~15
        r = self.heap_p
        self.heap_p += max(n, 16)
        return r

    # ---------- 钩子 ----------
    def _hooks(self):
        mu = self.mu

        def on_lib(uc, addr, size, user):
            name = self.imports.get(addr, '?')
            x = [uc.reg_read(UC_ARM64_REG_X0 + i) for i in range(6)]
            ret = 0
            if name in ('malloc', 'calloc'):
                ret = self.alloc(x[0] if name == 'malloc' else x[0] * max(x[1], 1))
            elif name == 'realloc':
                ret = self.alloc(x[1])
            elif name in ('strlen', '__strlen_chk'):
                s = self.cstr(x[0], 4096)
                ret = len(s) if s else 0
            elif name in ('strcmp', 'strncmp'):
                a, b = self.cstr(x[0]), self.cstr(x[1])
                if a is None or b is None:
                    ret = 0
                else:
                    if name == 'strncmp':
                        a, b = a[:x[2]], b[:x[2]]
                    ret = 0 if a == b else (1 if a > b else -1)
            elif name in ('memcpy', 'memmove'):
                try:
                    mu.mem_write(x[0], bytes(mu.mem_read(x[1], x[2])))
                except UcError:
                    pass
                ret = x[0]
            elif name == 'memset':
                try:
                    mu.mem_write(x[0], bytes([x[1] & 0xff]) * x[2])
                except UcError:
                    pass
                ret = x[0]
            elif name in ('__vsnprintf_chk', 'vsnprintf', '__vsprintf_chk', 'snprintf'):
                ret = self.do_printf(x)
            elif name == 'clock_gettime':
                try:
                    mu.mem_write(x[1], struct.pack('<qq', 1795596086, 985000000))
                except UcError:
                    pass
            elif name in ('arc4random', 'rand', 'random'):
                ret = 0x1234_5678
            elif name == '__system_property_get':
                try:
                    mu.mem_write(x[0], b'user\0')
                except UcError:
                    pass
                ret = 4
            self.lib_calls.append(dict(fn=name, args=x, ret=ret))
            uc.reg_write(UC_ARM64_REG_X0, ret & 0xffffffffffffffff)
            uc.reg_write(UC_ARM64_REG_PC, uc.reg_read(UC_ARM64_REG_X30))
        mu.hook_add(UC_HOOK_CODE, on_lib, begin=STUB_BASE, end=STUB_BASE + 0x40000)

        MID_GET = (33, 113, 144)          # GetMethodID / GetStaticFieldID / GetStaticMethodID

        def on_jni(uc, addr, size, user):
            idx = (addr - JNI_STUB_BASE) // JNI_STUB_STEP
            x = [uc.reg_read(UC_ARM64_REG_X0 + i) for i in range(6)]
            found = [s for s in (self.cstr(a) for a in x[1:6]) if s]
            if found:
                self.strings_seen.extend(found)
            ret = 0
            kind = ''

            def new_obj(kind, data=b'', cls=''):
                self.next_obj += 0x100
                h = self.next_obj
                ptr = 0
                if data:
                    ptr = JSTR_MEM + 0x100000 + (h - 0x6000_0000)
                    try:
                        self.mu.mem_write(ptr, bytes(data))
                    except UcError:
                        ptr = 0
                self.objs[h] = dict(kind=kind, data=data, ptr=ptr, cls=cls)
                return h

            # ---- 数组 ----
            if idx == 176:                      # NewByteArray
                h = new_obj('byte[]', bytes(x[1]))
                ret = h
                kind = f"NewByteArray {x[1]}"
            elif idx == 185:                    # GetByteArrayElements
                o = self.objs.get(x[1])
                ret = o['ptr'] if o else 0
            elif idx == 193:                    # ReleaseByteArrayElements
                pass
            elif idx == 201:                    # GetByteArrayRegion(arr, start, len, buf)
                o = self.objs.get(x[1])
                if o:
                    try:
                        self.mu.mem_write(x[3], bytes(o['data'][x[2]:x[2] + x[3]]))
                    except UcError:
                        pass
            elif idx == 209:                    # SetByteArrayRegion(arr, start, len, buf)
                o = self.objs.get(x[1])
                if o:
                    try:
                        buf = bytes(self.mu.mem_read(x[3], x[2]))
                    except UcError:
                        buf = b''
                    d = bytearray(o['data']); d[x[2]:x[2] + len(buf)] = buf
                    o['data'] = bytes(d)
                    kind = f"SetByteArrayRegion {len(buf)}B"
            # ---- 对象 ----
            elif idx == 28:                     # NewObject
                ret = new_obj('object', cls=f"obj{x[1]:x}")
                kind = "NewObject"
            elif idx == 34:                     # CallObjectMethod
                m = self.mids.get(x[2])
                ret = new_obj('object', cls=m[0] if m else '?')
                kind = f"CallObjectMethod {m}" if m else "CallObjectMethod"
            elif idx == 145:                    # CallStaticObjectMethod
                m = self.mids.get(x[2])
                ret = new_obj('object', cls=m[0] if m else '?')
                kind = f"CallStaticObjectMethod {m}" if m else "CallStaticObjectMethod"
            elif idx in (113, 94):              # GetStaticFieldID / GetFieldID
                name = self.cstr(x[2]) or '?'
                ret = 0x7000_0000 | (len(self.mids) + 1)
                self.mids[ret] = (name, self.cstr(x[3]) or '')
                kind = f"FIELD {name}"
            elif idx in (114, 95, 100, 116, 119):   # 取字段值
                ret = 0
            elif idx in MID_GET:
                name = self.cstr(x[2]) or f"?{x[2]:#x}"
                sig = self.cstr(x[3]) or f"?{x[3]:#x}"
                ret = 0x5000_0000 | (len(self.mids) + 1) << 8 | (idx & 0xff)
                self.mids[ret] = (name, sig)
                kind = f"MID {name}{sig}"
            elif idx == 6:                     # FindClass
                cname = self.cstr(x[1]) or ''
                ret = 0x5001_0000 | (len(self.classes) + 1) << 8
                self.classes[ret] = cname
                kind = f"FindClass {cname!r}"
                if cname:
                    self.strings_seen.append(cname)
            elif idx == 167:                   # NewStringUTF
                txt = self.cstr(x[1], 4096) or ''
                ret = new_obj('string', data=txt.encode() if txt else b'', cls='String')
                if txt:
                    self.strings_seen.append(txt)
                kind = f"NewStringUTF {txt[:60]!r}"
            elif idx == 169:
                ret = x[1]
            elif idx in (164, 168):
                s = self.cstr(x[1]); ret = len(s) if s else 0
            elif idx == 4:
                ret = 0x0001_0006
            elif idx in (21, 25, 31):
                ret = x[1] if idx != 31 else 0x5002_0000
            elif idx == 215:
                kind = f"RegisterNatives count={x[3]}"
            elif idx == 228:
                ret = JAVA_VM
            else:
                # 调用类：看哪个参数是我们发出去的 mid
                for pos, a in enumerate(x[1:6], start=1):
                    if a in self.mids:
                        n, sg = self.mids[a]
                        kind = f"CALL {n}{sg}"
                        break

            self.jni_calls.append(dict(idx=idx, args=x, strings=found, kind=kind))
            uc.reg_write(UC_ARM64_REG_X0, ret)
            uc.reg_write(UC_ARM64_REG_PC, uc.reg_read(UC_ARM64_REG_X30))
        mu.hook_add(UC_HOOK_CODE, on_jni, begin=JNI_STUB_BASE, end=JNI_STUB_BASE + 0x20000)

        def on_tls(uc, addr, size, user):
            try:
                w = struct.unpack('<I', uc.mem_read(addr, 4))[0]
            except UcError:
                return
            if (w & 0xFFFFFFE0) == 0xD53BD040:
                uc.reg_write(UC_ARM64_REG_X0 + (w & 0x1f), TLS_BASE)
                uc.reg_write(UC_ARM64_REG_PC, addr + 4)
        def on_vm(uc, addr, size, user):
            idx = (addr - VM_STUB) // 0x10
            x = [uc.reg_read(UC_ARM64_REG_X0 + i) for i in range(4)]
            ret = 0
            if idx == 6:                      # GetEnv(JavaVM*, void** env, jint version)
                try:
                    uc.mem_write(x[1], struct.pack('<Q', JNI_ENV_MEM))
                except UcError:
                    pass
                ret = 0
            uc.reg_write(UC_ARM64_REG_X0, ret)
            uc.reg_write(UC_ARM64_REG_PC, uc.reg_read(UC_ARM64_REG_X30))
        mu.hook_add(UC_HOOK_CODE, on_vm, begin=VM_STUB, end=VM_STUB + 0x10000)
        mu.hook_add(UC_HOOK_CODE, on_tls)

    # ---------- 迷你 printf ----------
    def do_printf(self, x):
        """__vsnprintf_chk(s, maxlen, flag, slen, fmt, va_list)
           AArch64 va_list = {void*__stack; void*__gr_top; void*__vr_top; int __gr_offs; int __vr_offs;}"""
        if len(x) >= 6:
            buf, maxlen, _flag, _slen, fmt_p, ap = x[:6]
        else:
            buf, maxlen, fmt_p, ap = x[0], x[1], x[2], x[3]
        fmt = self.cstr(fmt_p, 300) or ""
        try:
            stack, gr_top, vr_top, gr_offs, vr_offs = struct.unpack('<QQQii', self.mu.mem_read(ap, 32))
        except UcError:
            return 0
        state = {'gr': gr_offs, 'vr': vr_offs, 'stack': stack}

        def next_arg(fp=False):
            if fp:
                if state['vr'] < 0:
                    v = struct.unpack('<d', self.mu.mem_read(vr_top + state['vr'], 8))[0]
                    state['vr'] += 8
                    return v
            else:
                if state['gr'] < 0:
                    v = struct.unpack('<Q', self.mu.mem_read(gr_top + state['gr'], 8))[0]
                    state['gr'] += 8
                    return v
            v = struct.unpack('<Q', self.mu.mem_read(state['stack'], 8))[0]
            state['stack'] += 8
            return v

        out, i = [], 0
        while i < len(fmt):
            c = fmt[i]
            if c != '%':
                out.append(c); i += 1; continue
            j = i + 1
            while j < len(fmt) and fmt[j] in '-+ #0123456789.lh':
                j += 1
            conv = fmt[j] if j < len(fmt) else ''
            try:
                if conv in 'di':
                    out.append(str(next_arg()))
                elif conv == 'u':
                    out.append(str(next_arg() & 0xffffffffffffffff))
                elif conv in 'xX':
                    out.append(format(next_arg(), 'x' if conv == 'x' else 'X'))
                elif conv == 'p':
                    out.append(hex(next_arg()))
                elif conv == 's':
                    out.append(self.cstr(next_arg(), 400) or "")
                elif conv == 'c':
                    out.append(chr(next_arg() & 0xff))
                elif conv in 'fFgGeE':
                    out.append(str(next_arg(True)))
                elif conv == 'l' or conv == '':
                    out.append(fmt[i:j + 1])
                else:
                    out.append(fmt[i:j + 1])
            except UcError:
                out.append('')
            i = j + 1
        text = ''.join(out)
        raw = text.encode('utf-8', 'replace')[:max(0, maxlen - 1)]
        try:
            self.mu.mem_write(buf, raw + b'\0')
        except UcError:
            pass
        return len(raw)

    # ---------- 运行 ----------
    def run(self):
        mu = self.mu
        mu.mem_write(JSTR_MEM + 0x1000, b"/modular/v1/pages/32/home/main\0")
        try:
            payload = open(os.path.join(os.path.dirname(__file__), 'payload.txt')).read().encode()
        except Exception:
            payload = b"c1=1"
        mu.mem_write(JSTR_MEM + 0x2000, payload + b"\0")
        mu.mem_write(JSTR_MEM + 0x3000, b"1.0.0\0")
        # ① 执行 .init_array（82 个构造函数）：完成字符串表解密
        INIT = BIAS + 0x34ffd0
        okc = 0
        for i in range(82):
            a = struct.unpack('<Q', mu.mem_read(INIT + i * 8, 8))[0]
            if not a:
                continue
            try:
                mu.reg_write(UC_ARM64_REG_X0, 0)
                mu.reg_write(UC_ARM64_REG_SP, STACK + STACK_SZ - 0x1000)
                mu.emu_start(a, 0xFFFF0000, count=300000)
                okc += 1
            except UcError:
                okc += 1
        self.init_ok = okc
        try:
            self.sample_classname = bytes(mu.mem_read(BIAS + 0x359848, 16))
        except UcError:
            self.sample_classname = b''

        # ② 再运行 JNI_OnLoad
        self.onload_err = None
        mu.reg_write(UC_ARM64_REG_X0, JAVA_VM)
        mu.reg_write(UC_ARM64_REG_X1, STACK + STACK_SZ - 0x200)   # &env 输出位
        try:
            mu.emu_start(BIAS + ONLOAD_OFF, 0xFFFF0000, count=2_000_000)
        except UcError as e:
            self.onload_err = str(e)
        # 复位参数再跑 GS
        for r, v in ((UC_ARM64_REG_X0, JNI_ENV_MEM), (UC_ARM64_REG_X1, 0),
                     (UC_ARM64_REG_X2, JSTR_MEM + 0x1000),
                     (UC_ARM64_REG_X3, JSTR_MEM + 0x2000),
                     (UC_ARM64_REG_X4, 1795596086985), (UC_ARM64_REG_X5, 1),
                     (UC_ARM64_REG_X6, JSTR_MEM + 0x3000)):
            mu.reg_write(r, v)
        err = None
        try:
            mu.emu_start(BIAS + TARGET_OFF, 0xFFFF0000, count=3_000_000)
        except UcError as e:
            err = str(e)
        return err, mu.reg_read(UC_ARM64_REG_PC)


def main():
    e = Emu()
    print(f"GLOB_DAT 解析 {e.glob_count} 处 | 桩 {e.stub_next} 个")
    err, pc = e.run()
    print(f"init_array 执行 {e.init_ok} 个 | 类名样例 {e.sample_classname}")
    print(f"JNI_OnLoad: {e.onload_err}")
    print(f"结束: err={err} pc={pc:#x}")
    print(f"库调用 {len(e.lib_calls)} 次 | JNI 调用 {len(e.jni_calls)} 次")
    print("\n=== JNI 调用序列（含运行时解密出的字符串）===")
    for j in e.jni_calls[:120]:
        tag = j.get('kind') or ''
        print(f"  [{j['idx']:3}] {tag:60} {j['strings']}")
    print("\n=== 观测到的字符串（去重）===")
    seen = []
    for s in e.strings_seen:
        if s not in seen:
            seen.append(s)
    for s in seen[:80]:
        print("   ", s)
    json.dump(dict(jni=e.jni_calls, lib=e.lib_calls, strings=seen),
              open("trace.json", "w"), indent=1)


if __name__ == '__main__':
    main()
