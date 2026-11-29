#!/usr/bin/env python3
"""One-shot PDP probe (device side).

Sends exactly ONE product-detail request through the App's own OkHttp stack
(so: real token, real TLS, device network) and prints the result.

Usage:
  python3 tools/pdp_once.py [--pid 9787204758] [--vid 96218951074] [--raw]
  python3 tools/pdp_once.py --url "https://cmapi.coupang.com/..."

Why: the App itself is refused on this route in our current environment; this
script is the 10-second way to re-test after changing the network
(e.g. tethering the phone to a Korean consumer connection).
"""
import argparse
import re
import subprocess
import sys
import time

SERIAL = "9dddab12"
PKG = "com.coupang.mobile"


def adb(*a):
    return subprocess.run(["adb", "-s", SERIAL, "shell"] + list(a),
                          capture_output=True, text=True).stdout


def logcat(tag):
    out = subprocess.run(["adb", "-s", SERIAL, "logcat", "-d", "-s", tag],
                         capture_output=True, text=True).stdout
    return [re.sub(rf"^.*{tag}\s*:\s*", "", l, count=1) for l in out.splitlines()
            if tag in l and not l.startswith("---")]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--pid", default="9787204758")
    ap.add_argument("--vid", default="96218951074")
    ap.add_argument("--url", default="")
    ap.add_argument("--view", default="/pdp")
    ap.add_argument("--raw", action="store_true")
    a = ap.parse_args()

    url = a.url or (
        "https://cmapi.coupang.com/modular/v1/endpoints/2333/sdp/v2/platform/products/"
        f"{a.pid}?vendorItemId={a.vid}&useNewAPIConvention=true&responseType=FLATTENED"
    )
    adb("logcat", "-c")
    adb("am", "broadcast", "-a", "com.coupang.probe.HTTP", "-p", PKG,
        "--es", "u", url, "--es", "v", a.view)
    line = ""
    for _ in range(15):
        time.sleep(2)
        out = logcat("CPHTTP")
        if out:
            line = out[-1]
            break
    if not line:
        print("NO-RESPONSE (broadcast not handled? app killed? network hang?)")
        return 1
    status = line.split("|", 1)[0]
    body = line.split("|", 2)[-1] if "|" in line else ""
    print(f"URL    : {url}")
    print(f"STATUS : {status}")
    if a.raw:
        print(f"BODY   : {body[:400]}")
    else:
        print(f"BODY   : {body[:180]}")
    if status == "200":
        print("\n✅ 200 —— 该路由在当前网络下放行；接着跑 tools/brand_shop.py 拿商品，"
              "或把响应体用 tools/extract_cards.py 的 displayItem 解析器抽字段")
    elif status == "403" and '"rand"' in body:
        print("\n❌ 403 rand —— 仍是 Coupang WAF 的「访问风险」拒绝（真机 App 同样被拒）。"
              "换出口网络后重跑本脚本即可。")
    return 0


if __name__ == "__main__":
    sys.exit(main())
