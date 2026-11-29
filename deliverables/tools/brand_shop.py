#!/usr/bin/env python3
"""Brand-shop product collector (allowed route, no login).

Route: GET /modular/v1/pages/11/products/brand-shop?brandName=<name>
Cards: entityList[i].type == PRODUCT_VITAMIN -> entity.displayItem
Pagination: rData.nextPageKey  (e.g. "123|20")

Usage:
  python3 tools/brand_shop.py "나이키" [pages]
Writes captures/caps/brandshop_products.jsonl
"""
import json
import os
import sys
import urllib.parse

sys.path.insert(0, os.path.dirname(__file__))
from curl_cffi import requests as creq  # noqa: E402
from hfetch import build_headers, sig_for  # noqa: E402

HOST = "https://cmapi.coupang.com"
OUT = os.environ.get("OUT", "captures/caps/brandshop_products.jsonl")


def get(path):
    s = sig_for(path)
    if not s or "|" not in s:
        raise RuntimeError(f"sig fail {path} {s}")
    h = build_headers(path)
    h["x-cp-s"] = s.split("|", 1)[1].strip()
    return creq.get(HOST + path, headers=h, impersonate="chrome", timeout=60)


def money(pair):
    """['44,000','원'] -> '44,000'"""
    if isinstance(pair, list) and pair:
        return str(pair[0]).replace(",", "")
    return None


def row(di, brand):
    return {
        "productId": di.get("id"),
        "itemId": di.get("itemId"),
        "vendorItemId": di.get("vendorItemId"),
        "brand": brand,
        "title": di.get("title"),
        "optionName": di.get("itemName"),
        "originalPrice": money(di.get("originalPrice")),
        "salesPrice": money(di.get("salesPrice")),
        "discountRate": di.get("discountRate"),
        "discountRateValue": di.get("discountRateValue"),
        "ratingCount": di.get("ratingCount"),
        "ratingAverage": di.get("ratingAverage"),
        "soldOut": di.get("soldOut"),
        "thumbnail": di.get("thumbnailSquare") or di.get("thumbnailPanorama"),
        "rocket": bool(di.get("rocketDelivery") or di.get("isRocket") or False),
    }


def main():
    brand = sys.argv[1] if len(sys.argv) > 1 else "나이키"
    max_pages = int(sys.argv[2]) if len(sys.argv) > 2 else 3
    q = urllib.parse.quote(brand)
    nk = ""
    rows = []
    for p in range(max_pages):
        path = f"/modular/v1/pages/11/products/brand-shop?brandName={q}&cartSessionId={os.environ.get('CP_SID','')}"
        if nk:
            path += f"&nextPageKey={urllib.parse.quote(nk)}"
        r = get(path)
        if r.status_code != 200:
            print(f"page{p+1}: HTTP {r.status_code} {r.text[:100]}")
            break
        rd = r.json().get("rData") or {}
        n = 0
        for e in rd.get("entityList", []):
            if e.get("type") == "PRODUCT_VITAMIN":
                rows.append(row(e["entity"]["displayItem"], brand))
                n += 1
        nk = rd.get("nextPageKey") or ""
        print(f"page{p+1}: {n} cards, totalCount={rd.get('totalCount')} nextPageKey={nk!r}")
        if not nk:
            break
    os.makedirs(os.path.dirname(OUT) or ".", exist_ok=True)
    with open(OUT, "w") as f:
        for r in rows:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")
    print(f"wrote {len(rows)} rows -> {OUT}")
    if rows:
        print(json.dumps(rows[0], ensure_ascii=False, indent=1))


if __name__ == "__main__":
    main()
