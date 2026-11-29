#!/usr/bin/env python3
"""Route admission matrix v2.

Re-tests the routes the archive classified as "gateway blocked", plus
control routes and route-existence probes, and writes a JSON matrix.

Key design points:
  * every request carries a *fresh* sid from /v3/intro (archive used stale ones)
  * for each route we record status, body size, rCode and the first bytes,
    so "403 rand" (gateway) vs "200 RET0002/9999" (business) is machine-checkable

Usage: python3 tools/route_matrix.py [out.json]
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from curl_cffi import requests as creq  # noqa: E402
from hfetch import build_headers, sig_for  # noqa: E402

HOST = "https://cmapi.coupang.com"
OUT = os.path.join(os.path.dirname(__file__), "..",
                   "deliverables", "evidence", "route_matrix_v2.json")


def get(path, view="/home", extra=None):
    s = sig_for(path)
    if not s or "|" not in s:
        return {"path": path, "error": f"sigfail:{s}"}
    h = build_headers(path, view, extra)
    h["x-cp-s"] = s.split("|", 1)[1].strip()
    r = creq.get(HOST + path, headers=h, impersonate="chrome", timeout=60)
    txt = r.text
    try:
        rc = r.json().get("rCode")
    except Exception:
        rc = None
    return {
        "path": path,
        "status": r.status_code,
        "bytes": len(r.content),
        "rCode": rc,
        "gateway403": '"rand"' in txt[:80],
        "head": txt[:160].replace("\n", " "),
        "server": r.headers.get("server"),
        "cdn": r.headers.get("x-cdn-server"),
    }


def main():
    out_path = sys.argv[1] if len(sys.argv) > 1 else OUT
    sid = get("/v3/intro?isSimpleCategory=true&executeType=N")["path"]  # ensure oracle warm
    intro = get("/v3/intro?isSimpleCategory=true&executeType=N")
    # fetch fresh sid body
    s = sig_for("/v3/intro?isSimpleCategory=true&executeType=N")
    h = build_headers("/v3/intro?isSimpleCategory=true&executeType=N")
    h["x-cp-s"] = s.split("|", 1)[1].strip()
    sid = creq.get(HOST + "/v3/intro?isSimpleCategory=true&executeType=N", headers=h,
                   impersonate="chrome", timeout=60).json()["rData"]["sid"]
    print("fresh sid:", sid)

    PID, IID, VID = "9724755552", "29101641029", "93821536847"
    cases = [
        # --- controls (expected open) ---
        ("intro", "/v3/intro?isSimpleCategory=true&executeType=N"),
        ("home page1", f"/modular/v1/pages/32/home/main?apiCall=true&cartSessionId={sid}"),
        ("home page2", f"/modular/v1/pages/32/home/main?curPage=2&cartSessionId={sid}&apiCall=true&nextPageKey="),
        ("home page2 no sid", "/modular/v1/pages/32/home/main?curPage=2&apiCall=true&nextPageKey="),
        ("home page9", f"/modular/v1/pages/32/home/main?curPage=9&cartSessionId={sid}&apiCall=true&nextPageKey="),
        ("categories/all", "/v3/categories/all"),
        ("variable-templates", "/modular/v1/endpoints/112234/variable-templates?lastModifiedAt=1792550221000&nextPageKey="),
        ("home category 10102", "/modular/v1/endpoints/10102/api/v1/home/category"),
        ("preference-categories", "/v3/modular/home/preference-categories?preference="),
        # --- brand shop family (the new discovery) ---
        ("brand-shop 나이키", "/modular/v1/pages/11/products/brand-shop?brandName=%EB%82%98%EC%9D%B4%ED%82%A4"),
        ("brand-shop p2", "/modular/v1/pages/11/products/brand-shop?brandName=%EB%82%98%EC%9D%B4%ED%82%A4&nextPageKey=123%7C20"),
        ("brand-shop +keyword", "/modular/v1/pages/11/products/brand-shop?brandName=%EB%82%98%EC%9D%B4%ED%82%A4&keyword=%EC%96%91%EB%A7%90"),
        ("brand-shop component", "/modular/v1/pages/12/products/brand-shop/components/1?brandName=%EB%82%98%EC%9D%B4%ED%82%A4"),
        # --- previously "blocked" ---
        ("2333 PDP", f"/modular/v1/endpoints/2333/sdp/v2/platform/products/{PID}?sid={sid}"),
        ("2334 PDP item", f"/modular/v1/endpoints/2334/sdp/v2/platform/products/{PID}?sid={sid}"),
        ("PDP option-list", f"/modular/v1/endpoints/2338/sdp/v2/platform/products/{PID}/option-list?itemId={IID}&vendorItemId={VID}"),
        ("pages/1 link-categories comp",
         f"/modular/v1/pages/1/link-categories/components/208725?cartSessionId={sid}&entrySize=0&sourceType=gm_crm_oms&lazyLoadStrategy=0&priceDropSelected=false&filterVersion=V2"),
        ("pages/43 search-home", "/modular/v1/pages/43/search-home"),
        ("v3/categories/home", "/v3/categories/home?treeNavigateType=V2"),
        ("v3/products search", "/v3/products?keyword=%EC%96%91%EB%A7%90"),
        ("v3/sections", "/v3/sections"),
        ("v3/autocomplete 12994", "/modular/v1/endpoints/12994/autocomplete?q=%EC%96%91%EB%A7%90"),
        # --- route existence probes (structure, not admission) ---
        ("pages/1 home/main (wrong res)", "/modular/v1/pages/1/home/main"),
        ("pages/32 link-categories", "/modular/v1/pages/32/link-categories"),
        ("2333 junk res", "/modular/v1/endpoints/2333/nonexistent-junk"),
        ("10102 junk res", "/modular/v1/endpoints/10102/nonexistent-junk"),
        ("999999 junk endpoint", "/modular/v1/endpoints/999999/whatever"),
        # --- legacy product routes ---
        ("v3/products/{id}", f"/v3/products/{PID}"),
        ("v3/products/{id}/options", f"/v3/products/{PID}/options"),
        ("v3/deal/content", f"/v3/deal/content/{PID}"),
        ("v3/products/components", "/v3/products/components/396617?page=1&size=20"),
    ]
    rows = []
    for label, path in cases:
        r = get(path)
        r["label"] = label
        rows.append(r)
        flag = "GATEWAY403" if r.get("gateway403") else str(r.get("status"))
        print(f"{label:34s} {flag:>10} {r.get('bytes'):>7} rCode={r.get('rCode')}")
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "w") as f:
        json.dump({"generated": "2026-11-26T12:00+08:00", "sid_used": sid, "rows": rows},
                  f, ensure_ascii=False, indent=1)
    print("wrote", out_path)


if __name__ == "__main__":
    main()
