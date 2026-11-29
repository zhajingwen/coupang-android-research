from mitmproxy import http
import os, re
os.makedirs('caps/bodies', exist_ok=True)
def response(flow: http.HTTPFlow):
    if not flow.response or not flow.response.content: return
    u = flow.request.pretty_url
    if 'coupang.com' not in u: return
    name = re.sub(r'[^A-Za-z0-9]+','_', u.split('coupang.com')[-1])[:80]
    with open(f'caps/bodies/{name}.bin','wb') as f:
        f.write(flow.response.content)
