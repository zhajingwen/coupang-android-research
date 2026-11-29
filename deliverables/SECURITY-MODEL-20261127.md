# Coupang Android 风控维度全景（SECURITY MODEL）

> 归档：2026-11-27（UTC+8）；2026-11-28 增补 STAGE24（keybox 吊销判断修正 + 第二层 App 自读环境暴露面）、STAGE25（strong_pif 真 App 实测 L1–L4 打通；L6a「签不出」限定旧镜像、精确化为四缺口；**内容层 403 实测闭环**——不需登录的 `/v3/categories/home` 仍 403，证「组件就绪 ≠ 云端实测 verdict」）
> App：`com.coupang.mobile` 9.5.1
> 依据：本目录 23 个阶段 + STAGE23（模拟器侧 Play Integrity 定位）+ STAGE24（Replay Integrity + 模拟器暴露面）+ STAGE25（strong_pif 真 App 实测 L1–L4）+ ADJUDICATION（真机侧硬件证明实测）
> 定位：这是「风控维度」的横切总览；成因证据链见 `STAGE25-STRONGPIF-REALAPP-L1L4-20261128.md` / `STAGE24-REPLAYINTEGRITY-EMUEXPOSURE-20261128.md` / `STAGE23-PLAYINTEGRITY-20261127.md` / `ADJUDICATION-20261126.md` / `REPORT.md §2`。

---

## 一、一句话

**Coupang 把风控从「验请求」(L1–L5，软件可破) 升级到了「验硬件」(L6，不可破)。**
高价值数据(SDP/搜索)的最后一道门不看请求有多完美，只看设备是不是 Google 背书的合格真机——
这是整个体系里唯一无法用软件手段跨越的维度。

---

## 二、8 层纵深风控维度（按请求穿透顺序，由外到内）

| 层 | 维度 | 机制 / 凭据 | 拦截对象 | 客户端可控性 | 状态 |
|---|---|---|---|---|---|
| **L1 边缘指纹** | Akamai | TLS/HTTP2 指纹(JA3/JA4)、`_abck`/`bm_sz` cookie；403 页含 `errors.edgesuite.net` | 裸客户端(非浏览器/App 指纹)，裸 curl 打任何路径都 403 | 用真 App 栈即可过 | ✅ 已过 |
| **L2 地理/网络** | 出口 IP | 必须韩国 IP；`X-COUPANG-ORIGIN-REGION`/`TARGET-MARKET=KR` | 非韩 IP → 启动页 `Network connection is not working`，首页都加载不出 | 韩国代理可控 | ✅ 已过 |
| **L3 请求签名** | `X-Signature` | `SHA-256(X-Timestamp + PCID尾段)`，**无密钥**；PCID 存 `wl_pcid`(SharedPrefs) | 篡改/重放 | 可离线复算(只需 PCID) | ✅ 已破 |
| **L3 请求签名** | `x-cp-s` | ECDH(P-256)+AES-GCM+**单调计数器**；`s1` 签 **14 段 canonical**(非 path)，算法版本 `1.1.0` | 伪造请求 | native 可复现(需设备 oracle) | ✅ 已破 |
| **L4 会话** | `sid` | `/v3/intro` 下发 → `cartSessionId`/`sid` 绑定内容请求 | 无会话/陈旧 sid → 403/空壳 | 刷新即可 | ✅ 已破 |
| **L5 网关准入** | 路由级分档 | **`method + path 模板` × 设备可信度**；200/403 同 IP 按路由并存 | 高价值路由(SDP/PLP 入口/搜索/类目/sections) | 取决于 L6 | ⚠️ 门在此 |
| **L6 设备完整性** | **Play Integrity STRONG** | Google 签 verdict(**Standard API**，`warmUpIntegrityToken` 走 `ExpressIntegrityService`) | 模拟器/改机(只能到 `DEVICE` 级) | **不可伪造** | 🔴 核心墙 |
| **L6 设备完整性** | **RKP + Key Attestation** | `remoteprovisioning.googleapis.com` 供应；`setAttestationChallenge` → TEE RootOfTrust(`deviceLocked`/`verifiedBootState`) | 伪造锁态(硬件如实揭穿) | **不可伪造**（keybox 伪造组件可到 STRONG 就绪，但 ≠ 云端实测过墙，见 §四） | 🔴 核心墙 |
| **L7 App 自读环境** | **模拟器/环境特征直读** | App 进程直读 `ro.kernel.qemu=1`/`ro.hardware=ranchu`/`ro.build.fingerprint`/`/dev/goldfish*` 等 | 模拟器/改机(PIF 够不着此层) | 属性可 resetprop 伪装；goldfish 节点/缺传感器删不掉，只能逐 App hook，金融级仍不保证隐身 | 🟡 独立维度(STAGE24) |
| **L7 设备指纹/反欺诈** | **Incognia**(第三方) | `service2/4.us.incognia.com`；位置+设备指纹风险分 | 高风险设备画像 | SDK 可 hook(但掐断后 SDP 仍 403，非单点充分) | 🟡 辅助信号 |
| **L7 设备标识** | PCID / c8 滚动 id | `wl_pcid`(SharedPrefs)、`x-cp-s` 的 c8 每请求滚动设备 id | 设备追踪/黑名单 | 可读可改 | ◻️ 标识非门禁 |
| **L8 行为/账号** | 登录态、限速、埋点 | 频率/冷却、`abtest`/`mercury.coupang.com` 埋点、登录凭据 | 异常频率、匿名高价值访问 | 部分可控 | ◻️ 非逆向问题 |

> **STAGE25 精确化（L6a，2026-11-28）**：测试机换到 `google_apis_playstore`(**真 Phonesky**) 后 Play Integrity API **可签令牌**——PDP-RECHECK 的「令牌签不出」**仅对旧 `google_apis` 桩镜像成立**。L6a 剩余障碍精确化为四项**可测**缺口：①**Google 账号=0**（Standard API `warmUpIntegrityToken` 退化）②`Ready for STRONG` 是组件就绪 **≠ 云端实测 verdict** ③integrity token 缓存可能为旧 DEVICE 级（须清缓存重签）④型号 `sdk_gphone64_arm64` 在 `User-Agent`/`coupang-app` 头**裸奔**，与 STRONG 自相矛盾；外加服务端 DroidGuard 可能据 `goldfish`/`ranchu` **封顶 DEVICE**。L1–L4 已在真 App 实测打通（韩国出口 IP + `X-Signature`/`x-cp-s` 双签 + `sid` + 多条 `RET0000`）。**实测闭环（2026-11-28 续）**：不需登录的 `/v3/categories/home` 仍 **403**（`Volley: Unexpected response code 403`），首页瀑布流商品加载不出（空白占位）——证**服务端实测 verdict 并未到 STRONG**（`Ready for STRONG` 仅组件就绪，命中缺口②＋服务端 DroidGuard 封顶）；补缺口①（登录 Google 账号）时 **Google 自身反欺诈拦截登录**（强制手机验证），账号杠杆在本模拟器走死。PDP(2333) 与类目/搜索同属 L5/L6 同一道门，内容层整体被封 ⇒ PDP 亦不可达（非登录问题）。L6「物理题/核心墙」结论由此获**正面实测支撑**（不再是"待补"）。

---

## 三、三个认知要点

**1. 门禁是「路由 × 设备可信度」二维矩阵，不是一刀切**
同设备、同 IP、同签名：低价值路由(首页 feed / brand-shop / 埋点)免设备证明 → 200；
高价值路由(SDP/PLP/搜索)要 STRONG 证明 → 403。

**2. L1–L5 是「算法/协议题」，已全部攻破**
指纹、签名(X-Signature/x-cp-s)、会话均软件可复现，前 22 阶段逐条还原(签名 17/17 比对通过)。

**3. L6 是「物理题」，是真正的核心墙**
设备完整性(Play Integrity STRONG + 硬件 Key Attestation)把「是不是一台干净未改机真机」做成**硬件层物理事实**：
Google 私钥签 verdict(hook 改不了签名) + 服务端验签(本地伪造过不了) + TEE 如实报告启动态(改机必被揭穿)。
L7 的 Incognia 是叠加软风控(可 hook，但非主门)。

---

## 四、关键澄清（勿再错挂）

- **`x-cp-s` 的 `c7` 不是硬件证明载体**：解码为 91B 裸 P-256 公钥(SPKI)，**无证书链、无 attestation 扩展**，
  对所有路由相同 → 服务端凭它无法验硬件背书。硬件证明走的是**带外通道**：Play Integrity + RKP + `setAttestationChallenge` 密钥。
- **「IP 信誉」已证伪**：真韩国移动 IP(SK Telecom/LG U+) + 新 sid，SDP 仍 403（STAGE23）。IP 只决定 L2 准入，不决定 SDP。
- **keybox 吊销判断修正（STAGE24）**：此前「本机 keybox 被 Google 拉黑/共享」是 **KeyAttestation 1.8.4 旧信任列表的误报**。Replay Integrity 实时对照 Google 吊销列表确认：当前 keybox（serial `7b1b1e61…`）未吊销、`can reach STRONG`、有效期 2026-12-09，补上指纹后组件级 **Ready for STRONG**。但这是**组件就绪 ≠ 云端实测 verdict**（后者仍需 Cloud 项目号）；且与 PDP-RECHECK 所述「本镜像无 Phonesky/Google 账号 → 令牌签不出」并存——组件齐全是必要非充分。L6 仍是核心墙。
- **Play Integrity 与「App 自读环境」是两层（STAGE24）**：PIF/TEESimulator 只在 GMS/DroidGuard 进程内改指纹（骗 Google 的 L6）；App 风控 SDK 在自己进程里直接读 `ro.kernel.qemu`/`goldfish` 等（L7 直读）——**PIF 完全够不着**。故 L6 三绿就绪 ≠ App 看不出模拟器。QEMU(ranchu) 内核级痕迹在原生镜像上无法彻底抹除，属性伪装+LSPosed hook 过多数检测，支付环节仍可能被识破。

---

## 五、受保护接口的研究路径（前沿方法论，非绕过）

对 L6(Play Integrity STRONG + 服务端验签)**无稳定纯软件绕过**。两条路：

### 路线一：伪造硬件证明（脆弱，猫鼠游戏，不建议用于持续研究）
- **TEE attestation 私钥提取**（如三星 Keymaster IV 重用 CVE-2021-25444 系列）→ 离线签伪造 attestation；弱点：依赖特定型号漏洞 + 密钥被 Google 吊销即失效。
- **Keybox 注入**：`TrickyStore` + 泄露 keybox 伪造 Key Attestation 为 locked/green，配 `Shamiko`(隐藏 root) + `PIF`(伪造 fingerprint)。能稳定过 `DEVICE` 级，但 **`STRONG` 依赖 Google 后端硬件评估，keybox 被吊销即塌** → 对 Coupang(要 STRONG)不可靠。

### 路线二：满足硬件证明 + 非侵入观测（稳定，研究正道）★
关键事实：**attestation 只验启动链/bootloader 锁/系统完整性，不验运行时是否走代理**；唯一障碍是 cert pinning。
- **方案 A**：干净锁定未 root 真机(过 STRONG 产合法凭据) + 旁路 mitmproxy + 定向 pinning 脱钩。
- **方案 B（凭据/观测分离）**：设备1(干净真机)只产合法 Play Integrity/x-cp-s/sid；设备2(root 研究机)跑 frida 解析客户端逻辑(不求过 STRONG)；在有效期内把凭据喂研究客户端(注意 token nonce/短效/单次、x-cp-s 单调计数器，重放窗口小)。
- **方案 C**：云真机农场(AWS Device Farm / Genymotion Cloud 真机)规模化产凭据。

### 推荐工作流（本 case）
```
① 干净锁定真机(过STRONG) ──► 合法 Play Integrity + x-cp-s + sid
② 旁路 mitmproxy + 真机 pinning 脱钩 ──► SDP 完整请求/响应结构
③ root 研究机 + frida ──► x-cp-s/签名/Incognia 运行时逻辑(不求过STRONG)
④ 韩国代理(已就绪) ──► 满足 L2 地理准入
```
**一句话**：前沿不是"更强的绕过"，而是"用合格硬件满足它、把插桩移到不破坏它的层"。

---

## 六、交叉引用
- keybox 吊销修正 + 第二层暴露面：`STAGE24-REPLAYINTEGRITY-EMUEXPOSURE-20261128.md`
- 成因证据链：`STAGE23-PLAYINTEGRITY-20261127.md`、`captures/stage23_20261127/evidence.md`
- 真机侧硬件证明实测：`ADJUDICATION-20261126.md`、`hw_attestation_onchip_20261126.txt`
- 签名/协议细节：`REPORT.md §2`、`AUTH-FLOW.md`、`API-INVENTORY.md`
- 真锁态 A/B 闭环计划：`STAGE22-LOCKSTATE-20261126.md`
- **L7/L6 环境检测 + x-cp-s native 逆向 + model 篡改实验**：`captures/frida-envdetect-20261128/ENV-DETECTION.md`（frida 实测：DeviceSecuritySdk→libcdssdk.so RASP 清单；DroidGuard 读 verifiedbootstate/vbmeta 全空；GS=x-cp-s 生成器、E 把 model 加密进 c4；篡改 c4 的 model 后 `/v3/categories/home` 仍 403，坐实 L6 为唯一封顶墙）
