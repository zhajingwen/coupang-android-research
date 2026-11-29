#!/usr/bin/env python3
"""
repack_apk.py —— 保持条目与压缩方式的重打包器（替换式，不重建资源）

为什么不用 `zip -r`：Android 11+ 要求 resources.arsc 以 STORED（不压缩）方式
存放，`extractNativeLibs=false` 要求 lib/*.so 以 STORED + 页对齐存放。
通用 zip 打包会把它们 Deflate 掉 → 安装失败或 .so 加载失败。

本脚本逐条搬运官方 APK，保留原始 compress_type / 目录结构 / 时间戳，
只替换显式指定的条目，并丢弃 META-INF 旧签名。

用法:
  repack_apk.py --src base.apk --out new.apk \
      --drop 'classes*.dex' \
      --add  classes*.dex=workspace/full_dec/build/apk/classes*.dex \
      --add  AndroidManifest.xml=workspace/full_dec/build/apk/AndroidManifest.xml \
      --add  res/xml/network_security_config.xml=/tmp/nsc.xml
"""
import argparse
import fnmatch
import os
import sys
import zipfile

SIGNATURE_PATTERNS = (
    "META-INF/MANIFEST.MF",
    "META-INF/*.SF",
    "META-INF/*.RSA",
    "META-INF/*.DSA",
    "META-INF/*.EC",
)


def is_signature_entry(name: str) -> bool:
    """只判定 v1 签名相关条目，其它 META-INF/** 一律保留。"""
    up = name.upper()
    if name == "META-INF/MANIFEST.MF":
        return True
    return any(fnmatch.fnmatch(up, p.upper()) for p in SIGNATURE_PATTERNS[1:])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--drop", action="append", default=[],
                    help="glob (相对于 APK 内路径)，匹配的条目被丢弃")
    ap.add_argument("--add", action="append", default=[],
                    help="dest=src 形式；dest 支持 glob 批量（如 classes*.dex=DIR）")
    args = ap.parse_args()

    drops = list(args.drop)
    adds = {}
    for spec in args.add:
        dest, src = spec.split("=", 1)
        if "*" in dest and os.path.isdir(src):
            for name in sorted(os.listdir(src)):
                if fnmatch.fnmatch(name, dest):
                    adds[name] = os.path.join(src, name)
        else:
            adds[dest] = src

    dropped, added = [], []
    with zipfile.ZipFile(args.src) as zin, \
            zipfile.ZipFile(args.out, "w", zipfile.ZIP_STORED) as zout:
        for info in zin.infolist():
            name = info.filename
            if is_signature_entry(name):
                # 只丢旧签名；META-INF/services/** 等必须保留，
                # 否则 Kotlin 协程的 MainDispatcherFactory 服务注册会丢失
                # → ExceptionInInitializerError: Module with the Main dispatcher is missing
                continue
            if any(fnmatch.fnmatch(name, g) for g in drops):
                dropped.append(name)
                continue
            if name in adds:
                continue  # 延后写入替换件
            zi = zipfile.ZipInfo(name, date_time=info.date_time)
            zi.compress_type = info.compress_type
            zi.external_attr = info.external_attr
            zi.internal_attr = info.internal_attr
            zi.create_system = info.create_system
            data = zin.read(name)
            if zi.compress_type == zipfile.ZIP_DEFLATED:
                import zlib
                zout.writestr(zi, data, compress_type=zipfile.ZIP_DEFLATED,
                              compresslevel=9)
            else:
                zout.writestr(zi, data, compress_type=zipfile.ZIP_STORED)

        # 替换条目：dex / 清单 / res xml 均用 DEFLATED（与原包一致）
        for dest, src in sorted(adds.items()):
            if not os.path.exists(src):
                sys.exit(f"[repack] 缺少替换源: {src}")
            zi = zipfile.ZipInfo(dest, date_time=(2026, 11, 26, 0, 0, 0))
            zi.compress_type = zipfile.ZIP_DEFLATED
            zi.external_attr = 0o644 << 16
            with open(src, "rb") as fh:
                zout.writestr(zi, fh.read(), compress_type=zipfile.ZIP_DEFLATED,
                              compresslevel=9)
            added.append(dest)

    print(f"[repack] {args.src} -> {args.out}")
    print(f"[repack] 丢弃 {len(dropped)} 条: {', '.join(dropped[:6])}"
          + (" ..." if len(dropped) > 6 else ""))
    print(f"[repack] 写入 {len(added)} 条替换件")


if __name__ == "__main__":
    main()
