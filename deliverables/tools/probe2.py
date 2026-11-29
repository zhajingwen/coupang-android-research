import subprocess, time, base64, re, datetime
S="9dddab12"
TS=re.compile(r"^(\d\d-\d\d \d\d:\d\d:\d\d\.\d\d\d)")
def adb(*a): return subprocess.run(["adb","-s",S,"shell"]+list(a),capture_output=True,text=True).stdout
def logcat_since(tag, since):
    o=subprocess.run(["adb","-s",S,"logcat","-d","-s",tag],capture_output=True,text=True).stdout
    out=[]
    for l in o.splitlines():
        m=TS.match(l)
        if not m: continue
        if m.group(1) >= since:
            out.append(re.sub(rf"^.*{tag}\s*:\s*","",l,count=1))
    return out
def now():
    return subprocess.run(["adb","-s",S,"shell","date +'%m-%d %H:%M:%S.%3N'"],capture_output=True,text=True).stdout.strip()
def ensure_app():
    if not adb("pidof","com.coupang.mobile").strip():
        adb("monkey","-p","com.coupang.mobile","-c","android.intent.category.LAUNCHER","1"); time.sleep(12)
def sig_for(path):
    t0=now()
    adb("am","broadcast","-a","com.coupang.probe.RUN","-p","com.coupang.mobile","--es","p",path)
    for _ in range(8):
        time.sleep(1.5)
        v=logcat_since("CPPROBE",t0)
        if v: return v[-1]
    return None
def fetch(path, view="/products", raw_url=None, auth=None):
    s=sig_for(path)
    if not s: return "SIG-NONE",""
    b=base64.b64decode(s.strip().split("|",1)[1])
    kv=dict(x.split("=",1) for x in b.decode(errors="ignore").split("&") if "=" in x)
    cps=base64.b64encode(b).decode(); s1=kv.get("s1","")
    t0=now(); time.sleep(0.2)
    url = raw_url or f"https://cmapi.coupang.com{path}"
    cmd=["am","broadcast","-a","com.coupang.probe.HTTP","-p","com.coupang.mobile",
         "--es","u",url,"--es","s",s1,"--es","g",cps,"--es","v",view]
    if auth: cmd += ["--es","a",auth]
    adb(*cmd)
    head="timeout"; body=""
    for _ in range(9):
        time.sleep(2)
        h=logcat_since("CPHTTP",t0); bb="".join(logcat_since("CPBODY",t0))
        if h or bb: head=h[-1] if h else ""; body=bb; break
    return head, body
