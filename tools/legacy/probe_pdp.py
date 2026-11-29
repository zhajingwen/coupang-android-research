#!/usr/bin/env python3
"""设备恢复后：用 App 内 OkHttp + 探针签名 请求 PDP，带正确 sid。"""
import subprocess, base64, json, time, sys

W = "192.168.0.27:5555"
def adb(*a):
    return subprocess.run(["adb","-s",W,"shell"]+list(a), capture_output=True, text=True).stdout
def logcat(tag):
    return subprocess.run(["adb","-s",W,"logcat","-d","-s",tag],
                          capture_output=True, text=True).stdout.strip().splitlines()

h = json.load(open('caps/headers.json'))
fields = h['coupang-app'].split('|')
sid = fields[21] if len(fields) > 21 else ''
print(f"cartSessionId = {sid!r}")
PID = sys.argv[1] if len(sys.argv) > 1 else "9787204758"
path = f"/modular/v1/endpoints/2333/sdp/v2/platform/products/{PID}"

adb("logcat","-c")
adb("am","broadcast","-a","com.coupang.probe.RUN","-p","com.coupang.mobile","--es","p",path)
time.sleep(3)
out = logcat("CPPROBE")
if not out:
    print("签名探针无响应"); raise SystemExit(1)
sig = out[-1].split("CPPROBE : ")[-1]
code, data = sig.split('|',1)
raw = base64.b64decode(data+'='*(-len(data)%4))
kv = {}
for p in raw.decode().split('&'):
    if '=' in p: k,v=p.split('=',1); kv[k]=v
cps = base64.b64encode(raw).decode()
s1 = kv.get('s1','')
print(f"签名 code={code}  s1={s1[:28]}...")

for q in (f"?sid={sid}&productId={PID}", f"?sid={sid}", ""):
    url = f"https://cmapi.coupang.com{path}{q}"
    adb("logcat","-c")
    adb("am","broadcast","-a","com.coupang.probe.HTTP","-p","com.coupang.mobile",
        "--es","u",url,"--es","s",s1,"--es","g",cps,"--es","v","/products")
    time.sleep(7)
    out = logcat("CPHTTP")
    r = out[-1].split("CPHTTP  : ")[-1] if out else "无响应"
    print(f"{q or '(无query)':40} → {r[:100]}")
