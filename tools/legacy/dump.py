from mitmproxy import http
import json, os
OUT = 'caps/flows.jsonl'
def response(flow: http.HTTPFlow):
    rec = {
        "method": flow.request.method,
        "url": flow.request.pretty_url,
        "status": flow.response.status_code if flow.response else None,
        "req_headers": dict(flow.request.headers),
        "resp_headers": dict(flow.response.headers) if flow.response else {},
        "req_body_len": len(flow.request.content or b""),
        "req_body": (flow.request.content or b"")[:1500].decode('utf-8','replace'),
        "resp_len": len(flow.response.content or b"") if flow.response else 0,
    }
    with open(OUT,'a') as f:
        f.write(json.dumps(rec, ensure_ascii=False)+"\n")
