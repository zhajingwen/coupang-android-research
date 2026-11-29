#!/usr/bin/env python3
"""Differential probe runner.

Run a list of (label, path, extra_headers, method) variants against
cmapi.coupang.com using the in-app signature oracle and report
status/size/first bytes.  Prints a compact table.
"""
import sys

sys.path.insert(0, "tools")
from curl_cffi import requests as creq  # noqa: E402
from hfetch import build_headers, sig_for  # noqa: E402


def one(path, extra=None, view="/home", method="GET", body=None, sign=True):
    h = build_headers(path, view, extra)
    if sign:
        s = sig_for(path)
        if not s or "|" not in s:
            return (-1, 0, f"SIGFAIL {s}")
        h["x-cp-s"] = s.split("|", 1)[1].strip()
    url = f"https://cmapi.coupang.com{path}"
    r = creq.request(method, url, headers=h, data=body, impersonate="chrome",
                     timeout=40, allow_redirects=False)
    return (r.status_code, len(r.content), r.text[:120].replace("\n", " "))


def run(cases):
    for label, path, extra, view, method in cases:
        code, n, txt = one(path, extra, view, method)
        print(f"{label:38s} {code:>4} {n:>7}  {txt}")
