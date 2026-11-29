import re, subprocess, base64, time, sys, json
def sh(c): return subprocess.run(["adb","-s","9dddab12","shell",c],capture_output=True,text=True).stdout
def logs(tag,since=None):
    o=subprocess.run(["adb","-s","9dddab12","logcat","-d","-s",tag],capture_output=True,text=True).stdout
    return [re.sub(rf"^.*{tag}\s*:\s*","",l,count=1) for l in o.splitlines() if tag in l]
def fetch(url, out):
    p=url.split("cmapi.coupang.com",1)[1].split("?")[0]
    sh("logcat -c"); time.sleep(0.8)
    sh(f"am broadcast -a com.coupang.probe.RUN -p com.coupang.mobile --es p '{p}'")
    sig=None
    for _ in range(5):
        time.sleep(2); v=logs("CPPROBE")
        if v: sig=v[-1]; break
    if not sig: return "SIG-NONE",0
    code,data=sig.strip().split("|",1)
    kv=dict(x.split("=",1) for x in base64.b64decode(data).decode(errors="ignore").split("&") if "=" in x)
    cps=base64.b64encode(base64.b64decode(data)).decode(); s1=kv["s1"]
    sh("logcat -c"); time.sleep(0.8)
    sh(f"am broadcast -a com.coupang.probe.HTTP -p com.coupang.mobile --es u '{url}' --es s '{s1}' --es g '{cps}' --es v /home")
    head=""
    for _ in range(20):
        time.sleep(2)
        h=logs("CPHTTP"); b="".join(logs("CPBODY"))
        if h: head=h[-1][:40]
        if b and len(b)>5000: break
    body="".join(logs("CPBODY"))
    if out and body: open(out,"w").write(body)
    return head, len(body)
if __name__=="__main__":
    url=sys.argv[1]; out=sys.argv[2] if len(sys.argv)>2 else None
    h,n=fetch(url,out); print(h, n)
