from mitmproxy import http
import json, time
def request(flow: http.HTTPFlow):
    u = flow.request.pretty_url
    if 'cmapi.coupang.com' in u:
        rec={"ts":time.time(),"url":u,"method":flow.request.method,
             "headers":dict(flow.request.headers),
             "body":(flow.request.content or b"")[:800].decode('utf-8','replace')}
        with open('caps/live.jsonl','a') as f: f.write(json.dumps(rec,ensure_ascii=False)+"\n")
