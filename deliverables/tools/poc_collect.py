#!/usr/bin/env python3
"""PoC：把 cmapi 的 RDS 服务端驱动 UI 响应解析成题面要求的商品 schema

用法:
  python3 poc_collect.py --src <body.json>          # 离线：解析已抓到的响应
  python3 poc_collect.py --live --serial 9dddab12   # 在线：探针现取（需设备）

题面要求字段:
  productId / name / options / brand / category / seller / listPrice / salePrice / discountPct
"""
import argparse, json, re, sys

def txt(node):
    """从 RDS_TEXT_VIEW 结构里取纯文本（支持 textExpression 嵌套）"""
    if not isinstance(node, dict): return None
    d = node.get("data") or {}
    if isinstance(d.get("text"), str): return d["text"]
    for it in d.get("textExpression") or []:
        t = txt(it)
        if t: return t
    return None

def money(s):
    if not s: return None
    m = re.findall(r"[\d,]+", s)
    return int(m[0].replace(",", "")) if m else None

def pct(s):
    if not s: return None
    m = re.search(r"(\d+(?:\.\d+)?)\s*%", s)
    return float(m.group(1)) if m else None

def extract(payload):
    """遍历 RDS 树，抓所有 productUnitItems 卡片"""
    out, seen = [], set()
    def walk(o):
        if isinstance(o, dict):
            if "productUnitItems" in o:
                items = ((o["productUnitItems"].get("data") or {}).get("items") or [])
                for it in items:
                    c = it.get("content") or {}
                    pid = it.get("id")
                    if not pid or pid in seen: continue
                    seen.add(pid)
                    rec = {
                        "productId":   pid,
                        "name":        txt(c.get("title")),
                        "options":     None,                     # PDP 专属
                        "brand":       None,                     # PDP 专属
                        "category":    None,                     # 需 categoryId→名称映射（12383 可补）
                        "seller":      None,                     # PDP 专属
                        "listPrice":   money(txt(c.get("anchorPrice"))),
                        "salePrice":   money(txt(c.get("finalPrice"))),
                        "discountPct": pct(txt(c.get("productDiscountRate"))),
                        "vendorItemId": None,
                        "image":       ((c.get("productImage") or {}).get("data") or {}).get("url"),
                    }
                    out.append(rec)
            for v in o.values(): walk(v)
        elif isinstance(o, list):
            for v in o: walk(v)
    walk(payload)
    return out

def lenient_json(s, max_try=400):
    """CPBODY 分块日志可能截断，从尾部向前找可解析的闭合点"""
    try: return json.loads(s)
    except Exception: pass
    cands = [i for i, ch in enumerate(s) if ch == "}"][-max_try:]
    for cut in reversed(cands):
        try: return json.loads(s[:cut+1])
        except Exception: continue
    return {}

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src")
    ap.add_argument("--live", action="store_true")
    ap.add_argument("--serial")
    ap.add_argument("--out", default="poc_products.json")
    a = ap.parse_args()

    if a.live:
        if not a.serial: sys.exit("--live 需要 --serial")
        import importlib.util
        spec = importlib.util.spec_from_file_location("probe", "probe2.py")
        m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
        m.ensure_app()
        # 大响应（~140 KB）分块日志较慢，这里放宽到 ~80 s
        h, body = "", ""
        t0 = m.now()
        import subprocess, time as _t
        subprocess.run(["adb","-s",a.serial,"shell","am","broadcast","-a","com.coupang.probe.HTTP",
                        "-p","com.coupang.mobile","--es","u","https://cmapi.coupang.com/modular/v1/pages/32/home/main?apiCall=true",
                        "--es","v","/home"], capture_output=True)
        for _ in range(40):
            _t.sleep(2)
            hh = m.logcat_since("CPHTTP", t0)
            bb = "".join(m.logcat_since("CPBODY", t0))
            if hh or len(bb) > 2000:
                h, body = (hh[-1] if hh else ""), bb
            if len(body) > 100000 or (h and body):
                break
        print("HTTP:", h[:60], "body:", len(body))
        data = lenient_json(body) if body.strip().startswith("{") else {}
    else:
        data = json.load(open(a.src))

    recs = extract(data)
    json.dump(recs, open(a.out, "w"), ensure_ascii=False, indent=1)

    fields = ["productId","name","options","brand","category","seller","listPrice","salePrice","discountPct"]
    print(f"\n解析到 {len(recs)} 条商品记录\n")
    filled = {f: sum(1 for r in recs if r.get(f) is not None) for f in fields}
    print(f"{'字段':<14}{'覆盖':<8}")
    for f in fields:
        n = filled[f]
        mark = "✅" if n == len(recs) and n else ("⚠️" if n else "❌")
        print(f"  {f:<12}{n}/{len(recs):<6}{mark}")
    for r in recs[:3]:
        print("\n" + json.dumps(r, ensure_ascii=False))

if __name__ == "__main__":
    main()
