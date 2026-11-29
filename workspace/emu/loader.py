#!/usr/bin/env python3
"""libcdssdk.so 的 Unicorn 加载器骨架：映射段 + 应用重定位 + 跑起来。"""
import struct, sys
from unicorn import *
from unicorn.arm64_const import *
from capstone import *

TARGET = 0x1297e4   # GS 的真实 file VMA（Ghidra 地址 = +0x100000）
SO = "/Users/test/Downloads/vmp-research-dsh/work/coupang/libs_all/lib/arm64-v8a/libcdssdk.so"

class ELF:
    def __init__(self, path):
        self.d = open(path, 'rb').read()
        d = self.d
        assert d[:4] == b'\x7fELF'
        self.machine = struct.unpack_from('<H', d, 0x12)[0]      # 183 = AArch64
        self.phoff, = struct.unpack_from('<Q', d, 0x20)
        self.shoff, = struct.unpack_from('<Q', d, 0x28)
        self.phentsize, self.phnum = struct.unpack_from('<HH', d, 0x36)
        self.shentsize, self.shnum, self.shstrndx = struct.unpack_from('<HHH', d, 0x3A)
        self.loads, self.dynsym, self.dynstr = [], [], b''
        self.relas, self.plt_relas, self.sections = [], [], {}
        self._parse()

    def _parse(self):
        d = self.d
        for i in range(self.phnum):
            o = self.phoff + i * self.phentsize
            p_type, p_flags = struct.unpack_from('<II', d, o)
            off, va, pa, fsz, msz, align = struct.unpack_from('<QQQQQQ', d, o + 8)
            if p_type == 1:  # PT_LOAD
                self.loads.append(dict(off=off, vaddr=va, filesz=fsz, memsz=msz, flags=p_flags))
        shdrs = []
        for i in range(self.shnum):
            o = self.shoff + i * self.shentsize
            name, typ, flags, addr, off, size, link, info, align, entsize = struct.unpack_from('<IIQQQQIIQQ', d, o)
            shdrs.append(dict(nameidx=name, typ=typ, addr=addr, off=off, size=size,
                              entsize=entsize, link=link))
        self.shdrs = shdrs
        self.shstr = shdrs[self.shstrndx]
        names = {}
        for i, sh in enumerate(shdrs):
            st = self.shstr['off'] + sh['nameidx']
            e = d.index(b'\0', st)
            names[d[st:e].decode()] = i
        self.names = names
        self.dynsym = shdrs[names['.dynsym']]
        ds = shdrs[names['.dynstr']]
        self.dynstr = d[ds['off']: ds['off'] + ds['size']]
        for sec in ('.rela.dyn', '.rela.plt'):
            if sec not in names: continue
            s = self.shdrs[names[sec]]
            out = self.relas if sec == '.rela.dyn' else self.plt_relas
            for i in range(s['size'] // 24):
                o = s['off'] + i * 24
                r_off, r_info, r_add = struct.unpack_from('<QQq', d, o)
                out.append((r_off, r_info & 0xffffffff, r_info >> 32, r_add))

    def sym_name(self, idx):
        s = self.dynsym
        o = s['off'] + idx * 24
        st_name, st_info, st_other, st_shndx, st_value, st_size = struct.unpack_from('<IBBHQQ', self.d, o)
        e = self.dynstr.index(b'\0', st_name)
        return self.dynstr[st_name:e].decode()

    def read(self, vaddr, size):
        for l in self.loads:
            if l['vaddr'] <= vaddr < l['vaddr'] + l['filesz']:
                o = l['off'] + (vaddr - l['vaddr'])
                return self.d[o:o + size]
        return b''


def main():
    elf = ELF(SO)
    print(f"PT_LOAD 段: {len(elf.loads)}  |  .rela.dyn: {len(elf.relas)}  |  .rela.plt: {len(elf.plt_relas)}")
    print(f"机器: {'AArch64' if elf.machine == 183 else elf.machine}")

    mu = Uc(UC_ARCH_ARM64, UC_MODE_ARM)

    # 1) 映射所有 PT_LOAD
    for l in elf.loads:
        start = l['vaddr'] & ~0xfff
        end = (l['vaddr'] + l['memsz'] + 0xfff) & ~0xfff
        mu.mem_map(start, end - start)
        mu.mem_write(l['vaddr'], elf.d[l['off']:l['off'] + l['filesz']])

    # 2) 额外区域：栈 / 堆 / 桩代码
    STACK, STACK_SZ = 0x2000_0000, 0x100000
    HEAP, HEAP_SZ = 0x3000_0000, 0x400000
    STUB, STUB_SZ = 0x4000_0000, 0x10000
    for a, s in ((STACK, STACK_SZ), (HEAP, HEAP_SZ), (STUB, STUB_SZ)):
        mu.mem_map(a, s)
    mu.reg_write(UC_ARM64_REG_SP, STACK + STACK_SZ - 0x1000)

    # 3) R_AARCH64_RELATIVE：value = base(0) + addend
    n_rel = 0
    for r_off, r_type, r_sym, r_add in elf.relas:
        if r_type == 1027:  # R_AARCH64_RELATIVE
            mu.mem_write(r_off, struct.pack('<Q', r_add & 0xffffffffffffffff))
            n_rel += 1
    print(f"已应用 RELATIVE 重定位: {n_rel}")

    # 4) 统计 PLT 导入
    imps = {}
    for r_off, r_type, r_sym, r_add in elf.plt_relas:
        if r_type == 1026:  # R_AARCH64_JUMP_SLOT
            imps[elf.sym_name(r_sym)] = r_off
    print("PLT 导入:", ", ".join(sorted(imps)))

    md = Cs(CS_ARCH_ARM64, CS_MODE_ARM)
    md.detail = False
    trace = []
    def hook_code(uc, addr, size, user):
        if len(trace) < 400:
            code = uc.mem_read(addr, size)
            for ins in md.disasm(bytes(code), addr):
                trace.append(f"{ins.address:#x}: {ins.mnemonic}\t{ins.op_str}")
    mu.hook_add(UC_HOOK_CODE, hook_code)

    # 5) 调 FUN_002297e4（GS）：x2/x3 假 jstring，x4 long，x5 bool，x6 假 jstring
    print("\n=== 执行 GS @0x1297e4 ===")
    mu.reg_write(UC_ARM64_REG_X0, 0x5000_0000)   # env
    mu.reg_write(UC_ARM64_REG_X1, 0)             # clazz
    mu.reg_write(UC_ARM64_REG_X2, 0x5000_1000)   # path
    mu.reg_write(UC_ARM64_REG_X3, 0x5000_2000)   # payload
    mu.reg_write(UC_ARM64_REG_X4, 1795596086985) # ts
    mu.reg_write(UC_ARM64_REG_X5, 1)             # open
    mu.reg_write(UC_ARM64_REG_X6, 0x5000_3000)   # version
    try:
        mu.emu_start(TARGET, 0, count=300)
    except UcError as e:
        print("UcError:", e)
    for line in trace[:120]:
        print("  ", line)

if __name__ == '__main__':
    main()
