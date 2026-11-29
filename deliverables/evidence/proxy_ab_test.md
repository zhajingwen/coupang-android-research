# 代理/地理对照实验（排除 geo 假设）

## 出口对照
| 出口 | IP | 结果 |
|---|---|---|
| 日本 VPN (G-Core) | 87.120.204.29 | PDP 403 `rand`，search 403 |
| 中国家宽 | 39.180.145.193 | PDP 403 `rand`，search 403 |
| **韩国 VPN (G-Core KR)** | **109.61.127.216** | **PDP 403 `rand`，`/v3/categories/home` 403 `rand`；10102 类目 200** |

⇒ **韩国出口同样被拦**，`rand` 里回显的就是当次出口 IP，说明它只是回显，不是判定依据。

## 客户端对照（同一设备、中国家宽）
| 客户端 | PDP 结果 |
|---|---|
| 重打包 probe 包（探针签名，已验证被服务端接受） | 403 `rand` |
| **原版 Play 签名包**（signatures 6b2ae82e，非 probe 的 1a956758） | 界面 "Network connection is not working" |
| 设备浏览器打开 `m.coupang.com/vp/products/{id}` | "You don't have permission to access the requested page."（带 `Ref: <rand>`） |

⇒ **原版 App 自己也拿不到 PDP**，所以不是重打包导致。

## 判别实验矩阵（结论：与这些因素都无关）
| 变量 | 结果 |
|---|---|
| 有效签名 vs 无签名 | 同样 403 |
| 重打包 token vs **原版 App 历史 token** | 同样 403（两者打 10102 都是 200） |
| 完整头 vs 精简头（逐字段 diff） | 头集合一致，唯一差异是无意义的 `baggage` |
| GET vs POST、带/不带 sid、正确/错误 productId | 同样 403 |
| 非 KR vs KR 出口 | 同样 403 |
| 登录态端点（购物车/心愿单/我的页） | 返回**业务错误**（`RET9999 Invalid request.` / 404），不是 `rand` 403 |

⇒ `403 + rand` 是一条**独立于认证的边缘策略层**。

## 最一致的归因：设备完整性（Play Integrity）
```
ro.build.fingerprint = Xiaomi/dipper/dipper:8.1.0/OPM1.171019.011/V9.5.5.0.OEAMIFA:user/release-keys
ro.build.version.release = 15      ← 与指纹自相矛盾（8.1.0 的指纹却跑 Android 15）
SDK = 35
```
指纹与系统版本不一致 ⇒ CTS profile mismatch ⇒ **Play Integrity 必挂**（BASIC/DEVICE 均不过）。
被测设备是定制 ROM + 非认证指纹，因此无论客户端怎么实现，PDP/搜索/类目首页都被网关拒绝。

## 由此得到的边界
- 可批量取：类目树、模板注册表、配置、购物车计数、首页首屏、部分 PDP 子块
- 需**设备可信**：PDP 主文档、搜索结果、类目首页、首页翻页
- 需**登录**（另一条独立档位）：购物车明细、心愿单、我的页（这些返回业务错误，可见与 rand 拦截不同层）

---

# 机场韩国节点实测（2026-11-25 23:55）

订阅：`https://sub-1.smjcdh.top/smjcd/api/v1/client/subscribe?token=…`（12 节点，早已导入为 `import sub`）

| 节点 | 出口 IP | cmapi 可达 | m.coupang.com |
|---|---|---|---|
| 韩国+cdn（VLESS/ws/tls, cdncdn.aikunapp） | **109.61.127.216（KR, G-Core Labs）** | 首测 10102 = 200；随后 **connect 超时** | 200 但只返回 15 B `welcome coupang` 占位 |
| 日本 cdn1 | 87.120.204.29 | 200 | — |
| 中国家宽（关代理） | 39.180.145.193 | 200 | — |

结论：
1. 机场的韩国节点是**机房 IP（G-Core）**，Coupang 对它先放行后封（短时内从 200 变超时），
   行为符合"数据中心 IP 被风控"。
2. `m.coupang.com` 在 KR 节点下返回 `welcome coupang` 占位页而不是商品页 ⇒ 仍未被视为正常韩国访客。
3. ⇒ 需要的不是"任意韩国 IP"，而是 **韩国住宅/ISP 段 IP**。
4. 登录态是第二条独立门槛（多机实测确认）：`RET4003` = 需登录；当前未登录时
   登录态端点返回业务错误而非 `rand` 403，说明两条门槛互不替代。
