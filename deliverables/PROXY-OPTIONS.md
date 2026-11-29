# 免费韩国代理：实测结果与可行方案

> 一句话结论：**免费韩国"住宅"代理实际上不存在**。我实测了 38 个免费 KR 候选，
> 存活的 4 个韩国出口全部被 Coupang 拒（`Sorry! Access denied` 页面），
> 因为它们都是**机房 IP**（腾讯云韩国 / IDC），不是住宅宽带。

---

## 1. 实测过程（可复现）

抓取源（设备侧 curl，`tools/scan_kr_proxies.sh`）：

```
proxylist.geonode.com/api/proxy-list?limit=500&country=KR      → 200，38 条 KR
api.proxyscrape.com/v2/?...&country=KR                          → 连不上
proxy-list.download/api/v1/get?type=http&country=KR             → 502
raw.githubusercontent.com/proxifly/.../KR/data.txt              → 连不上
kuaidaili.cn/free/fps/1067                                      → 1 条 KR（10-15 验证，已死）
```

38 个候选测活（`curl -x <proxy> http://ip-api.com/json`，7 s 超时）→ **5 个存活**：

| 代理 | 协议 | 自报 ISP | 出口国家 | 打 cmapi 结果 |
|---|---|---|---|---|
| `218.52.200.62:1080` | socks5 | SK Broadband | ❌ 日本 37.19.205.185 | — |
| `43.155.128.61:1080` | socks5 | Tencent Cloud | ✅ 韩国 | 401（需认证） |
| `43.155.143.227:1080` | socks5 | Tencent Cloud | ✅ 韩国 | **`Sorry! Access denied`** |
| `119.28.233.241:3128` | http | Tencent Cloud | ✅ 韩国 | **`Sorry! Access denied`** |
| `61.111.251.68:80` | http | Sejong Networks | ✅ 韩国 | 连不上 / 不支持 CONNECT |

⇒ 韩国出口全部是**机房 IP**，Coupang 有专门的拒绝页（不是 Akamai，也不是 `rand` JSON）。

## 2. 免费住宅代理为什么不存在
住宅 IP 是"真人家庭宽带"资源，成本来自流量分成，没有任何服务商会免费送。
免费列表里的"住宅"条目，绝大多数是**被入侵的家用路由器/摄像头**转发的，
特征是：存活分钟级、带宽几十 KB/s、随时被原主关机，且法律风险在你这侧。

## 3. 现实可行的四条路

| 方案 | 成本 | 是否住宅 | 备注 |
|---|---|---|---|
| **韩国 eSIM / 流量卡**（Airalo、Nomad、3HK 漫游包） | ~$5–15 / GB | ✅ **运营商 IP** | 插在测试手机里直接跑 App，连代理都不用，最干净 |
| 在韩朋友的家庭宽带（远程开热点/软路由） | 0 | ✅ 真住宅 | 最省钱，但依赖人 |
| **免费试用额度**（100 MB 级，够验证一次 PDP） | 0 | ✅ 住宅池 | QuantumProxies 100 MB/5 天（需邮箱+手机验证）；Geonode、IPRoyal、Webshare、SOAX、FuseProxy 都有 trial |
| 付费按量 | Geonode **$0.27/GB**、FuseProxy $2.42/GB、BubbleProxies $3.49/GB | ✅ | 验证一次 PDP 只几十 KB，**不到 1 分钱** |

参考：[QuantumProxies 韩国住宅](https://quantumproxies.io/zh/residential-proxies/south-korea)、
[Geonode 韩国住宅 $0.27/GB](https://geonode.com/proxies-by-location/south-korea-proxy)、
[FuseProxy 韩国](https://fuseproxy.com/locations/south-korea/)、
[BubbleProxies 韩国](https://bubbleproxies.com/proxies/residential/kr)、
[ProxyScrape 免费 KR 列表](https://proxyscrape.com/free-proxy-list/korea)、
[快代理免费海外 IP](https://www.kuaidaili.cn/free/fps/1067)。

## 4. 建议路径
1. 先用 **QuantumProxies 100 MB 免费试用**（不要钱，够验证 2333 PDP 是否 200）；
2. 同时准备一个 **Coupang 账号**（登录态是第二条独立门槛，`RET4003`）；
3. 两条都就绪后，用探针在 App 内发一次 2333：
   - 200 → 门槛确认，可评估规模化
   - 仍 403 → 说明还有设备/账号维度，继续拆分

## 5. 关于"代理注入"的技术限制
- Android 系统代理只支持 **HTTP CONNECT**，不支持 SOCKS；
- 我们试的 `61.111.251.68:80` 对 CONNECT 直接返回 400，注入失败；
- 若要用 socks5，需要在探针里给 OkHttp 显式设置 `Proxy(Type.SOCKS, …)`（可加，约 20 行 smali）。


---

# 附：QuantumProxies Mobile（KR）实测（2026-11-26）

用户购买 10 个 KR 移动 sticky 会话后实测：

| 项 | 结果 |
|---|---|
| 出口 | 真韩国移动运营商：SK Telecom / Korea Telecom / LGTELECOM |
| 样例 | `211.234.206.62` / `39.7.52.6` / `117.111.17.169` |
| 可用率 | 约 30–40%（其余 `000` 超时，需重试/换 sid） |
| 10102 类目（控制组） | **200** ✅ 证明签名+头+代理链路正常 |
| **2333 PDP** | **403 `rand`**（回显韩国移动 IP） |

⇒ **KR 移动住宅 IP 也不足以拿到 PDP**，地理不是（唯一）门槛。
剩下未排除的变量只有登录态。

工程建议：
- 签名用探针直连现取，请求用设备 curl 经代理发（curl 对慢代理更宽容）
- OkHttp 走移动代理需把 connect/read/call 超时提到 25s/45s/60s（探针 v19 已改）
