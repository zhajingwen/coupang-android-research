#!/usr/bin/env python3
"""
fetch_body.py —— 通过 App 自身 OkHttp 取一条 URL 的**完整解码正文**

背景（仪器盲点，2026-11-26 修正）：
  - 探针的 CPHTTP 日志是 "status||body" 单行，被 logcat 单条约 4 KB 上限截断；
  - CPDUMP 记的是**压缩后**原始字节，cmapi 的响应是 br/gzip，读出来是乱码。
  - 探针其实已经把**解码后**的正文按 2000 字切片打到 CPBODY 标签，本脚本负责重组。

用法:
  python3 tools/fetch_body.py "https://cmapi.coupang.com/.../pages/11/..." [--serial 9dddab12]
  python3 tools/fetch_body.py <url> --out /tmp/body.json --grep sellerName,vendorName
"""
import argparse
import re
import subprocess
import sys
import time

PKG = "com.coupang.mobile"


def sh(serial, *args):
    return subprocess.run(["adb", "-s", serial, "shell", *args],
                          capture_output=True, text=True).stdout


def log_lines(serial, tag):
    out = subprocess.run(["adb", "-s", serial, "logcat", "-d", "-s", tag],
                         capture_output=True, text=True).stdout
    res = []
    for line in out.splitlines():
        m = re.search(rf"\b{tag}\s*:\s?(.*)$", line)
        if m:
            res.append(m.group(1))
    return res


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("url")
    ap.add_argument("--serial", default="9dddab12")
    ap.add_argument("--view", default="/probe")
    ap.add_argument("--out", default="")
    ap.add_argument("--grep", default="")
    a = ap.parse_args()

    sh(a.serial, "logcat", "-c")
    sh(a.serial, "am", "broadcast", "-a", "com.coupang.probe.HTTP", "-p", PKG,
       "--es", "u", a.url, "--es", "v", a.view)

    head, chunks = "", []
    for _ in range(40):
        time.sleep(1.0)
        if not head:
            hl = log_lines(a.serial, "CPHTTP")
            if hl:
                head = hl[-1]
        chunks = log_lines(a.serial, "CPBODY")
        # 正文切片长度固定 2000，收满即止：再等一轮确认没有新增
        if head and chunks:
            before = len(chunks)
            time.sleep(1.2)
            again = log_lines(a.serial, "CPBODY")
            if len(again) == before:
                chunks = again
                break
            chunks = again

    if not head:
        print("TIMEOUT：没有 CPHTTP 响应", file=sys.stderr)
        return 2

    status, _, inline = head.partition("||")
    body = "".join(chunks) if chunks else inline
    print(f"status={status}  chunks={len(chunks)}  正文长度={len(body)}")
    if a.out:
        open(a.out, "w", encoding="utf-8").write(body)
        print(f"写入 {a.out}")
    else:
        print(body[:600])

    if a.grep:
        for k in a.grep.split(","):
            k = k.strip()
            print(f"  {k}: {body.count('\"' + k + '\"')}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
