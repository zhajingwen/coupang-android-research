#!/usr/bin/env python3
"""
res_parity.py —— 字节级资源对拍：重建包 vs 官方包

判定方式：逐条目比较 zip 里的 CRC32 + 未压缩大小 + 压缩方式。
因为"资源零改动重打包"是逐条搬运官方条目，所以除白名单外必须全部一致；
任何一条不一致 = 资源被改动，拒绝出厂。

比 aapt2 dump xmltree 逐文件对拍更快（几秒 vs 十几分钟），且是更强的判据
（字节相同 → 语义必然相同）。

用法:
  python3 tools/res_parity.py builds/probe_pristine30.apk [--official samples/base.apk]
退出码: 0 通过 / 1 资源被改动
"""
import argparse
import sys
import zipfile

# 允许差异的条目（我们故意的补丁）
ALLOWED = {
    "res/xml/network_security_config.xml",
    "AndroidManifest.xml",
}


def entry_facts(zf):
    facts = {}
    for i in zf.infolist():
        if i.is_dir():
            continue
        facts[i.filename] = (i.CRC, i.file_size, i.compress_type)
    return facts


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("target")
    ap.add_argument("--official", default="samples/base.apk")
    ap.add_argument("--show", type=int, default=40)
    a = ap.parse_args()

    with zipfile.ZipFile(a.official) as zo, zipfile.ZipFile(a.target) as zt:
        fo, ft = entry_facts(zo), entry_facts(zt)

    res_o = {k: v for k, v in fo.items() if k.startswith("res/")}
    res_t = {k: v for k, v in ft.items() if k.startswith("res/")}
    print(f"res 条目: 官方 {len(res_o)} / 目标 {len(res_t)}")

    missing = sorted(set(res_o) - set(res_t))
    extra = sorted(set(res_t) - set(res_o))
    changed = sorted(k for k in (set(res_o) & set(res_t)) if res_o[k] != res_t[k])
    unexpected = [k for k in changed + missing + extra if k not in ALLOWED]

    def show(title, items):
        if items:
            print(f"{title} ({len(items)}):")
            for k in items[: a.show]:
                print("   ", k)

    show("资源缺失", missing)
    show("资源多余", extra)
    show("资源被改动", changed)

    # 关键附加项：dex / arsc 存储方式
    with zipfile.ZipFile(a.target) as zt2:
        arsc = zt2.getinfo("resources.arsc")
        ok_arsc = arsc.compress_type == zipfile.ZIP_STORED
        dexes = [n for n in zt2.namelist() if n.startswith("classes") and n.endswith(".dex")]
        svc = [n for n in zt2.namelist() if n.startswith("META-INF/services/")]
    print(f"resources.arsc STORED 合规: {ok_arsc}")
    print(f"dex 数量: {len(dexes)}   META-INF/services 条目: {len(svc)}")

    ok = not unexpected and ok_arsc and len(svc) > 0
    print("RESULT:", "PASS" if ok else "FAIL")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
