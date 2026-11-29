#!/usr/bin/env python3
"""Host-side fetcher for cmapi.coupang.com.

Signing: x-cp-s comes from the in-app probe oracle (broadcast ->
CPPROBE log line "code|base64").  X-Signature = SHA-256(X-Timestamp) when
the PCID last digit is 0 (verified 2026-11-26).

Usage:
  python3 hfetch.py PATH_WITH_QUERY [--view /home] [--raw]
prints status, all response headers, body length and first N bytes.
"""
import base64
import hashlib
import json
import re
import subprocess
import sys
import time

from curl_cffi import requests as creq

import os
SERIAL = os.environ.get("CP_SERIAL", "9dddab12")
PKG = "com.coupang.mobile"
HOST = "cmapi.coupang.com"
TSRE = re.compile(r"^(\d\d-\d\d \d\d:\d\d:\d\d\.\d\d\d)")

# frozen from the real wire capture (evidence/wire_home_request.json)
COUPANG_APP = (
    "COUPANG|Android|15|9.5.1||dVR-Zb92Tp-79SNAvNXZwo:APA91bEBMCNsot_w20ln7LNfLFJhS8XAu0LD2Q2uXkOCkuOIxm-"
    "6Vcuc_Po6GWWUXBi1jjPJelcmzeF9woGk-1lO-jI3-ksqwmuV0ci_ZPK3-DIxbByO5sA|"
    "78bcbba1-2fd2-347c-9f54-09e9fe69f080|Y|MI 8|78bcbba12fd2c47c9f5409e9fe69f080|"
    "7628e7f6-a468-43ee-84ac-e97a7e12d70c|XXHDPI|17956205302139971905220||0||wifi|-1|||Asia/Shanghai|"
    "1e76824b89814785ae3d17c600776ac878a2c780||1080|420|-1|1.0|true"
)


def adb(*args):
    return subprocess.run(["adb", "-s", SERIAL, "shell"] + list(args),
                          capture_output=True, text=True).stdout


def now():
    return subprocess.run(["adb", "-s", SERIAL, "shell", "date +'%m-%d %H:%M:%S.%3N'"],
                          capture_output=True, text=True).stdout.strip()


def logcat_since(tag, since):
    out = subprocess.run(["adb", "-s", SERIAL, "logcat", "-d", "-s", tag],
                         capture_output=True, text=True).stdout
    lines = []
    for l in out.splitlines():
        m = TSRE.match(l)
        if m and m.group(1) >= since:
            lines.append(re.sub(rf"^.*{tag}\s*:\s*", "", l, count=1))
    return lines


def sig_for(path):
    t0 = now()
    adb("am", "broadcast", "-a", "com.coupang.probe.RUN", "-p", PKG, "--es", "p", path)
    for _ in range(10):
        time.sleep(1.5)
        v = logcat_since("CPPROBE", t0)
        if v:
            return v[-1].strip()
    return None


def servertime():
    """Device clock is already server-calibrated (COUPANG_TIME_DEVIATION)."""
    return int(time.time() * 1000) + 7 * 24 * 3600 * 1000 if False else int(adb("date +%s%3N").strip())


def build_headers(path_with_query, view="/home", extra=None):
    ts = str(int(adb("date +%s%3N").strip()))
    h = {
        "coupang-app": COUPANG_APP,
        "X-COUPANG-FONT-SCALE": "1.0",
        "run-mode": "production",
        "X-COUPANG-APP-REQUEST": "true",
        "baggage": "enable-upstream-tti-info=true",
        "x-cp-app-req-time": ts,
        "x-view-name": view,
        "X-COUPANG-TARGET-MARKET": "KR",
        "X-COUPANG-APP-NAME": "coupang",
        "X-CP-APP-ID": "com.coupang.mobile",
        "X-CMG-DCO": "1792550221000|411|1.0",
        "X-COUPANG-ORIGIN-REGION": "KR",
        "X-COUPANG-ACCEPT-LANGUAGE": "en-US",
        "X-Timestamp": ts,
        "X-Signature": hashlib.sha256(ts.encode()).hexdigest(),
        "User-Agent": "Dalvik/2.1.0 (Linux; U; Android 15; MI 8 Build/BP1A.250505.005)",
    }
    if extra:
        h.update(extra)
    return h


def main():
    path = sys.argv[1]
    view = "/home"
    verbose = "--raw" not in sys.argv
    if "--view" in sys.argv:
        view = sys.argv[sys.argv.index("--view") + 1]

    s = sig_for(path)
    if not s or "|" not in s:
        print("SIG-FAIL", s)
        return 1
    code, data = s.split("|", 1)
    if code != "0":
        print("SIG-ERR code=", code, data[:80])
        return 1
    xcps = data.strip()
    kv = dict(x.split("=", 1) for x in base64.b64decode(xcps).decode(errors="ignore").split("&") if "=" in x)

    headers = build_headers(path, view)
    headers["x-cp-s"] = xcps

    url = f"https://{HOST}{path}"
    r = creq.get(url, headers=headers, impersonate="chrome", timeout=40, allow_redirects=False)
    print(f"== {url}")
    print(f"STATUS {r.status_code}  len={len(r.content)}  c9={(base64.b64decode(xcps).decode(errors='ignore').split(chr(38))[8] if len(kv)>8 else '?')}")
    for k, v in r.headers.items():
        print(f"  H {k}: {v}")
    if verbose:
        body = r.content
        print("BODY", body[:600])
        try:
            j = r.json()
            print("JSON-KEYS", list(j.keys())[:40])
            print(json.dumps(j, ensure_ascii=False)[:2000])
        except Exception:
            pass
    return 0


if __name__ == "__main__":
    sys.exit(main())
