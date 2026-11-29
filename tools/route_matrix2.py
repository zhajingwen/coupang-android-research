#!/usr/bin/env python3
"""
route_matrix2.py —— 干净探针版路由准入矩阵（App 自身 OkHttp 发出）

要点（避免上一轮的三个方法学错误）：
  1. 每条请求之间清空 logcat，并轮询等待本次响应落地，不用固定 sleep；
  2. 记录"同一次会话、同一出口 IP、同一设备"下的成对对照（200 与 403 同时出现才有判别力）；
  3. rand 字段里的第三段是服务器看到的出口 IP —— 用来证明 200/403 出自同一出口。

用法:
  python3 tools/route_matrix2.py [--serial 9dddab12] [--out evidence/route_matrix_clean.json]
"""
import argparse
import json
import re
import subprocess
import time

PKG = "com.coupang.mobile"

ROUTES = [
    ("GET", 1, "v3/intro",              "/v3/intro?isSimpleCategory=true&executeType=I&sid="),
    ("GET", 2, "v3/categories/all",     "/v3/categories/all"),
    ("GET", 3, "brand-shop",            "/modular/v1/pages/11/products/brand-shop?brandName=%EB%82%98%EC%9D%B4%ED%82%A4"),
    ("GET", 4, "pdp-2333",              "/modular/v1/endpoints/2333/sdp/v2/platform/products/9787204758?vendorItemId=96218951074&useNewAPIConvention=true&responseType=FLATTENED"),
    ("GET", 5, "sdp-atf-ads",           "/modular/v1/pages/47/sdp-atf-ads/9787204758/96218951074?responseType=FLATTENED"),
    ("GET", 6, "search-home",           "/modular/v1/pages/43/search-home"),
    ("GET", 7, "review-bestReview",     "/v3/review/bestReview?productId=9787204758&page=1&size=5"),
    ("GET", 8, "rating-total-summary",  "/v3/review/rating-total-summary?productId=9787204758"),
    ("GET", 9, "plp-search",            "/v3/products/search?q=%EB%AC%BC%ED%8B%B0%EC%8A%88&page=1"),
    ("GET", 10, "mweb-vp",              "https://www.coupang.com/vp/products/9787204758"),
]


def sh(serial, *args):
    return subprocess.run(["adb", "-s", serial, "shell", *args],
                          capture_output=True, text=True).stdout


def fire(serial, url, view="/probe"):
    sh(serial, "logcat", "-c")
    sh(serial, "am", "broadcast", "-a", "com.coupang.probe.HTTP",
       "-p", PKG, "--es", "u", url, "--es", "v", view)
    for _ in range(12):
        time.sleep(1.2)
        out = subprocess.run(["adb", "-s", serial, "logcat", "-d", "-s", "CPHTTP"],
                             capture_output=True, text=True).stdout
        lines = [re.sub(r"^.*CPHTTP\s*:\s*", "", l) for l in out.splitlines()
                 if "CPHTTP" in l and "beginning of main" not in l]
        if lines:
            return lines[-1]
    return ""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--serial", default="9dddab12")
    ap.add_argument("--out", default="evidence/route_matrix_clean.json")
    a = ap.parse_args()

    rows = []
    for method, order, name, path in ROUTES:
        url = path if path.startswith("http") else "https://cmapi.coupang.com" + path
        raw = fire(a.serial, url)
        m = re.match(r"(\d{3})\|\|(.*)", raw, re.S)
        status = int(m.group(1)) if m else None
        body = m.group(2) if m else raw
        rand = ""
        mm = re.search(r'"rand":"([^"]+)"', body)
        if mm:
            rand = mm.group(1)
        ip = rand.split("_")[-1] if rand else ""
        rc = ""
        m2 = re.search(r'"rCode":"([^"]+)"', body)
        if m2:
            rc = m2.group(1)
        rows.append({
            "order": order, "name": name, "method": method,
            "path": path.split("?")[0], "status": status, "rCode": rc,
            "egress_ip_seen_by_server": ip, "rand": rand,
            "body_head": body[:180].replace("\n", " "),
        })
        print(f"[{order:>2}] {name:<20} status={status} rCode={rc or '-'} ip={ip or '-'}")
        time.sleep(2)

    with open(a.out, "w") as f:
        json.dump({"serial": a.serial, "collected_at": time.strftime("%Y-%m-%dT%H:%M:%S%z"),
                   "note": "App 自身 OkHttp；每条前后清 logcat 并轮询；同一会话同一出口",
                   "rows": rows}, f, ensure_ascii=False, indent=1)
    print(f"\n写入 {a.out}")


if __name__ == "__main__":
    main()
