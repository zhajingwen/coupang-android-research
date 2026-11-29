#!/usr/bin/env python3
"""Home-feed paginator + product extractor.

Flow (all in-process, no app needed after signature oracle):
  1. GET /v3/intro            -> sid
  2. GET pages/32/home/main   -> page 1 (apiCall=true, cartSessionId=sid)
  3. follow nextPageKey       -> page 2..N
  4. extract product cards (id/title/anchorPrice/finalPrice/discountRate)

Usage: python3 tools/collect.py [max_pages]
Writes captures/caps/pages/p<N>.json and prints per-page entity/type + product counts.
"""
import json
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__)))
from curl_cffi import requests as creq  # noqa: E402
from hfetch import build_headers, sig_for  # noqa: E402

HOST = "https://cmapi.coupang.com"
OUT = os.path.join(os.path.dirname(__file__), "..", "captures", "caps", "pages")
PRODUCT_KEYS = ("finalPrice", "anchorPrice", "productDiscountRate", "productUnitItems",
                "productId", "vendorItemId", "brandName", "sellerName")


def get(path, extra=None, view="/home"):
    s = sig_for(path)
    if not s or "|" not in s:
        raise RuntimeError(f"sig fail for {path}: {s}")
    h = build_headers(path, view, extra)
    h["x-cp-s"] = s.split("|", 1)[1].strip()
    r = creq.get(HOST + path, headers=h, impersonate="chrome", timeout=60)
    return r


def walk(o, hits):
    """collect dicts that look like product cards"""
    if isinstance(o, dict):
        k = set(o.keys())
        if ({"id", "title"} & k) and ({"finalPrice", "anchorPrice", "productId"} & k):
            hits.append(o)
        for v in o.values():
            walk(v, hits)
    elif isinstance(o, list):
        for v in o:
            walk(v, hits)


def main():
    max_pages = int(sys.argv[1]) if len(sys.argv) > 1 else 8
    os.makedirs(OUT, exist_ok=True)
    intro = get("/v3/intro?isSimpleCategory=true&executeType=N").json()
    sid = intro["rData"]["sid"]
    print("sid:", sid)

    nk = ""
    total_products = 0
    for page in range(1, max_pages + 1):
        if page == 1:
            path = f"/modular/v1/pages/32/home/main?apiCall=true&cartSessionId={sid}"
        else:
            path = (f"/modular/v1/pages/32/home/main?curPage={page}&cartSessionId={sid}"
                    f"&apiCall=true&nextPageKey={nk}&lastViewTime=0&lastViewItemId=")
        r = get(path)
        txt = r.text
        if r.status_code != 200:
            print(f"p{page}: HTTP {r.status_code} {txt[:100]}")
            break
        j = r.json()
        rd = j.get("rData") or {}
        with open(os.path.join(OUT, f"p{page}.json"), "w") as f:
            json.dump(j, f, ensure_ascii=False)
        pk = {k: txt.count(f'"{k}"') for k in PRODUCT_KEYS}
        hits = []
        walk(rd, hits)
        total_products += len(hits)
        types = {}
        for e in rd.get("entityList", []):
            types[e.get("type")] = types.get(e.get("type"), 0) + 1
        nk = rd.get("nextPageKey") or ""
        print(f"p{page}: {len(txt):>7}B types={types} productHits={len(hits)} "
              f"nextKey={len(nk)} keys={pk}")
        if hits:
            print("    sample:", json.dumps(hits[0], ensure_ascii=False)[:300])
        if not nk:
            print("    (no nextPageKey, feed end)")
            break
    print("total product-like dicts:", total_products)


if __name__ == "__main__":
    main()
