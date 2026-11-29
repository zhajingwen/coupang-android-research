from mitmproxy import http
import json
def response(flow: http.HTTPFlow):
    if 'coupang.com' not in flow.request.pretty_url: return
    rec={"m":flow.request.method,"u":flow.request.pretty_url.split('coupang.com')[-1][:110],
         "s":flow.response.status_code if flow.response else None,
         "n":len(flow.response.content or b"") if flow.response else 0,
         "b":(flow.response.content or b"")[:120].decode('utf-8','replace') if flow.response else ""}
    open('caps/flows3.jsonl','a').write(json.dumps(rec,ensure_ascii=False)+"\n")
