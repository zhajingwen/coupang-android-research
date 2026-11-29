#!/usr/bin/env python3
"""Extract product cards from captured modular pages.

A card lives in widget.data.productUnitItems[i] = {"id": vendorItemId, "content": {...}}
where content holds RDS_* nodes: productImage, title, anchorPrice /
unificationPriceFinalPrice / productDiscountRate / rating ...

Output: JSONL rows with
  vendorItemId, itemId, productId, title, finalPrice, anchorPrice,
  discountRate, imageUrl, rating, widgetId, page
"""
import json
import os
import re
import sys

PRICE_KEYS = ("unificationPriceFinalPrice", "finalPrice", "productSalePrice",
              "salePrice", "price")
ANCHOR_KEYS = ("anchorPrice", "basePrice", "originPrice", "strikePrice")
DISC_KEYS = ("productDiscountRate", "discountRate")


def texts(node):
    """collect every RDS_TEXT string under node"""
    out = []

    def w(o):
        if isinstance(o, dict):
            if o.get("type") == "RDS_TEXT" and isinstance(o.get("data"), dict):
                t = o["data"].get("text")
                if isinstance(t, str):
                    out.append(t)
            for v in o.values():
                w(v)
        elif isinstance(o, list):
            for v in o:
                w(v)
    w(node)
    return out


def joined(node):
    return "".join(texts(node)).strip()


def find_key(content, keys):
    for k in keys:
        if k in content:
            v = joined(content[k])
            if v:
                return v, k
    # one level deeper (some cards wrap in "content" or "view")
    for v in content.values():
        if isinstance(v, dict):
            for k in keys:
                if k in v:
                    t = joined(v[k])
                    if t:
                        return t, k
    return None, None


def card_rows(content, meta, page, widget_id, out):
    title = joined(content.get("title"))
    fp, fk = find_key(content, PRICE_KEYS)
    ap, ak = find_key(content, ANCHOR_KEYS)
    dr, dk = find_key(content, DISC_KEYS)
    rating = rating_count = None
    sr = content.get("productBusinessStarRating") or content.get("starRating")
    if isinstance(sr, dict):
        d = sr.get("data") or {}
        if isinstance(d, dict):
            rating = d.get("rating")
            rating_count = joined(d.get("endTextExpression")) or None
    img = None
    for k in ("productImage", "image", "thumbnail"):
        if k in content:
            node = content[k]
            for _ in range(4):
                if isinstance(node, dict) and "url" in node:
                    img = node["url"]
                    break
                if isinstance(node, dict) and "data" in node:
                    node = node["data"]
                else:
                    break
            if img:
                break
    out.append({
        "vendorItemId": meta.get("vendorItemId"),
        "itemId": meta.get("itemId"),
        "productId": meta.get("productId"),
        "title": title or None,
        "finalPrice": fp,
        "finalPriceKey": fk,
        "anchorPrice": ap,
        "discountRate": dr,
        "rating": rating,
        "ratingCount": rating_count,
        "imageUrl": img,
        "widgetId": widget_id,
        "page": page,
    })


def unit_items(node):
    """normalise {type,data:{items:[...]}} / {items:[...]} / [...] -> list"""
    if isinstance(node, list):
        return node
    if isinstance(node, dict):
        if isinstance(node.get("items"), list):
            return node["items"]
        d = node.get("data")
        if isinstance(d, dict) and isinstance(d.get("items"), list):
            return d["items"]
        if isinstance(d, list):
            return d
    return None


def walk(o, page, out, widget_id=None, meta_map=None):
    if isinstance(o, dict):
        wid = o.get("widgetId", widget_id)
        md = o.get("metadata")
        if isinstance(md, dict) and any(str(k).startswith("productUnit_") for k in md):
            meta_map = md
        units = unit_items(o.get("productUnitItems"))
        if units:
            for u in units:
                if not isinstance(u, dict):
                    continue
                vid = u.get("id")
                content = u.get("content") or {}
                meta = dict((meta_map or {}).get(f"productUnit_{vid}", {}) or {})
                meta.setdefault("vendorItemId", vid)
                card_rows(content, meta, page, wid, out)
        for v in o.values():
            walk(v, page, out, wid, meta_map)
    elif isinstance(o, list):
        for v in o:
            walk(v, page, out, widget_id, meta_map)


def main():
    pages_dir = sys.argv[1] if len(sys.argv) > 1 else "captures/caps/pages"
    rows = []
    for fn in sorted(os.listdir(pages_dir), key=lambda x: int(re.sub(r"\D", "", x) or 0)):
        if not fn.endswith(".json"):
            continue
        page = int(re.sub(r"\D", "", fn) or 0)
        j = json.load(open(os.path.join(pages_dir, fn)))
        walk(j.get("rData") or {}, page, rows)
    seen, ded = set(), []
    for r in rows:
        k = r["vendorItemId"] or (r["productId"], r["title"])
        if k in seen:
            continue
        seen.add(k)
        ded.append(r)
    out = "captures/caps/products_20261126.jsonl"
    with open(out, "w") as f:
        for r in ded:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")
    print(f"cards: {len(rows)} raw / {len(ded)} unique -> {out}")
    complete = [r for r in ded if r["vendorItemId"] and r["title"] and r["finalPrice"]]
    print(f"with vendorItemId+title+finalPrice: {len(complete)}")
    for fld in ("title", "finalPrice", "anchorPrice", "discountRate", "rating", "imageUrl",
                "itemId", "productId"):
        print(f"  {fld}: {sum(1 for r in ded if r.get(fld))}/{len(ded)}")
    if ded:
        print("sample:", json.dumps(ded[:3], ensure_ascii=False, indent=1)[:1200])


if __name__ == "__main__":
    main()
