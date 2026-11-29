#!/usr/bin/env python3
"""QuantumProxies 韩国住宅代理 → 在 App 内验证 cmapi

用法:
  export QP_KEY=qp_live_xxx
  python3 qp_kr_proxy.py --serial 9dddab12 [--sid <cartSessionId>] [--pid 35671790]

步骤:
  1. GET  /v1/public/proxies          列出套餐 → 取 orderId
  2. POST /v1/public/proxies/generate  country=kr, sticky → host:port:user:pass
  3. 探针经代理取 ip-api              确认出口是 KR 且是住宅 ISP
  4. 探针经代理打 10102 / 2333        看是否 200
"""
import argparse, base64, json, os, re, subprocess, sys, time, urllib.request

API = "https://api.quantumproxies.io"

def api(path, method="GET", body=None, key=None):
    """用 curl 走系统代理（本机 urllib 不支持 fake-ip 环境）"""
    cmd = ["curl","-s","-m","40","-X",method, API+path,
           "-H",f"Authorization: Bearer {key}","-H","Content-Type: application/json"]
    if body is not None:
        cmd += ["-d", json.dumps(body)]
    out = subprocess.run(cmd, capture_output=True, text=True).stdout
    try:
        return json.loads(out)
    except Exception:
        raise SystemExit(f"API 返回非 JSON: {out[:200]}")

def adb(serial, *a):
    return subprocess.run(["adb", "-s", serial, "shell"] + list(a),
                          capture_output=True, text=True).stdout

def ts_now(serial):
    return subprocess.run(["adb","-s",serial,"shell","date +'%m-%d %H:%M:%S.%3N'"],
                          capture_output=True,text=True).stdout.strip()

def logs(serial, tag, since):
    o = subprocess.run(["adb","-s",serial,"logcat","-d","-s",tag],capture_output=True,text=True).stdout
    out=[]
    for l in o.splitlines():
        m=re.match(r"^(\d\d-\d\d \d\d:\d\d:\d\d\.\d\d\d)", l)
        if m and m.group(1) >= since:
            out.append(re.sub(rf"^.*{tag}\s*:\s*","",l,count=1))
    return out

def ensure_app(serial):
    if not adb(serial,"pidof","com.coupang.mobile").strip():
        adb(serial,"monkey","-p","com.coupang.mobile","-c","android.intent.category.LAUNCHER","1")
        time.sleep(12)

def sig_for(serial, path):
    t0 = ts_now(serial)
    adb(serial,"am","broadcast","-a","com.coupang.probe.RUN","-p","com.coupang.mobile","--es","p",path)
    for _ in range(8):
        time.sleep(1.5)
        v = logs(serial,"CPPROBE",t0)
        if v: return v[-1]
    return None

def fetch(serial, path, proxy=None, view="/home", raw_url=None):
    s = sig_for(serial, path)
    if not s: return "SIG-NONE",""
    b = base64.b64decode(s.strip().split("|",1)[1])
    kv = dict(x.split("=",1) for x in b.decode(errors="ignore").split("&") if "=" in x)
    cps = base64.b64encode(b).decode(); s1 = kv.get("s1","")
    t0 = ts_now(serial); time.sleep(0.3)
    url = raw_url or f"https://cmapi.coupang.com{path}"
    cmd = ["am","broadcast","-a","com.coupang.probe.HTTP","-p","com.coupang.mobile",
           "--es","u",url,"--es","s",s1,"--es","g",cps,"--es","v",view]
    if proxy:
        host, port, user, pwd = proxy
        cmd += ["--es","ph",host,"--es","pn",str(port)]
        if user: cmd += ["--es","pu",user,"--es","pp",pwd or ""]
    adb(serial,*cmd)
    for _ in range(10):
        time.sleep(2)
        h = logs(serial,"CPHTTP",t0); bb = "".join(logs(serial,"CPBODY",t0))
        if h or bb: return (h[-1] if h else ""), bb
    return "timeout",""

def parse_proxy(s):
    """host:port:user:pass"""
    parts = s.split(":")
    if len(parts) == 2: return (parts[0], int(parts[1]), None, None)
    if len(parts) >= 4: return (parts[0], int(parts[1]), parts[2], ":".join(parts[3:]))
    raise SystemExit(f"无法解析代理串: {s}")

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--serial", required=True)
    ap.add_argument("--sid", default="")
    ap.add_argument("--pid", default="35671790")
    ap.add_argument("--key", default=os.environ.get("QP_KEY",""))
    a = ap.parse_args()
    if not a.key: raise SystemExit("缺少 QP_KEY")

    plans = api("/v1/public/proxies", key=a.key)["payload"]["proxies"]
    if not plans:
        print("⚠️  账号下没有生效的套餐 —— 请先在 app.quantumproxies.io 领取 100MB 试用")
        return 1
    for p in plans:
        print(f"套餐: {p.get('orderId')} type={p.get('planType')} 剩余={p.get('bandwidthLeft')} 到期={p.get('expiresAt')}")
    oid = plans[0]["orderId"]

    gen = api("/v1/public/proxies/generate", "POST", {
        "orderId": oid, "protocol": "http", "format": "host:port:user:pass",
        "quantity": 1, "country": "kr", "rotation": "sticky", "sessionTime": 10,
    }, key=a.key)
    strings = gen["payload"]["proxies"]
    print("生成:", strings[:1])
    proxy = parse_proxy(strings[0])

    ensure_app(a.serial)
    h,b = fetch(a.serial, "/", proxy=proxy, raw_url="http://ip-api.com/json?fields=country,query,isp")
    print("出口:", h[:70], "|", b[:90])

    h,b = fetch(a.serial, "/modular/v1/endpoints/10102/api/v1/home/category", proxy=proxy)
    print("10102:", h[:70], "| body", len(b), "B")

    if a.sid:
        h,b = fetch(a.serial, f"/modular/v1/endpoints/2333/sdp/v2/platform/products/{a.pid}?sid={a.sid}",
                    proxy=proxy, view="/products")
        print("PDP 2333:", h[:90], "| body", len(b), "B |", b[:80].replace("\n"," "))
    return 0

if __name__ == "__main__":
    sys.exit(main())
