# 最终状态与交接（FINAL STATUS）

> **正文已于 2026-11-27 同步至最新定论**，无需再回看旧版。风控全貌另见 `SECURITY-MODEL-20261127`；成因证据链见 `stages/ADJUDICATION-20261126`、`stages/STAGE23-PLAYINTEGRITY-20261127`。
> 三条关键结论（已同步到正文）：
> ① "点详情跳不过去" 是重打包资源打空 `@null` 的崩溃，已在 STAGE20 修复，官方原包同机同 IP 不崩；
> ② SDP/搜索 403 的根因**已坐实并精确**：不是登录态/IP/签名，而是 **设备硬件完整性门禁 = Play Integrity `STRONG_INTEGRITY`（Google 签 verdict）+ 硬件 Key Attestation**（真机侧 `setAttestationChallenge` 坐实 + 模拟器侧只能到 DEVICE 级定级，并发现第三方风控 Incognia）；
> ③ "IP 已排除""只剩登录态""硬件证明只是待验证假设" 等旧表述**全部撤回**——`x-cp-s` 的 c7 只是裸签名公钥，非证明载体。
>
> **2026-11-28 增补（STAGE24）**：㈠ 修正「本机 keybox 被吊销」误报——Replay Integrity 对照 Google 吊销列表确认未吊销、组件级 `Ready for STRONG`（有效期 Dec 9）；但组件就绪 ≠ 云端实测 verdict（仍需 Cloud 项目号），L6 核心墙结论不变。㈡ 新增一条独立风控维度：App 进程直读 `ro.kernel.qemu`/`ro.hardware=ranchu`/`/dev/goldfish*` 等模拟器特征（PIF 够不着），原生镜像无法彻底抹除。详见 `SECURITY-MODEL-20261127` 与 `stages/STAGE24-REPLAYINTEGRITY-EMUEXPOSURE-20261128`。
>
> **2026-11-28 增补（STAGE25）**：测试机换到 `strong`（`google_apis_playstore` **真 Phonesky**）后 **Play Integrity API 可签令牌（不再 -6）**——PDP-RECHECK 的「令牌签不出」**仅对旧 `google_apis` 桩镜像成立**。真 App 实测 **L1–L4 全打通**（韩国出口 IP `118.235.26.200` + `X-Signature`/`x-cp-s` 双签 + `sid`，多条 `RET0000 성공`），L6b TEESimulator 实时为 `com.coupang.mobile` 供证。L6a 旧「签不出」**精确化为四缺口**：Google 账号=0 ／ `Ready for STRONG` ≠ 云端实测 verdict ／ integrity token 缓存新鲜度 ／ 型号 `sdk_gphone64_arm64` 在 UA/头裸奔，外加服务端 DroidGuard 可能封顶 DEVICE。**内容层 403 实测闭环**：不需登录的 `/v3/categories/home` 仍 **403**（`Volley: Unexpected response code 403`），首页瀑布流商品加载不出——坐实**服务端实测 verdict 未到 STRONG**（`Ready for STRONG` 仅组件就绪，命中缺口②＋DroidGuard 服务端封顶）；补缺口①登录 Google 账号时被 **Google 自身反欺诈拦截**（强制手机验证），账号杠杆在本模拟器走死。PDP(2333) 与类目/搜索同门，内容层整体被封 ⇒ PDP 不可达（非登录问题）。**L6 核心墙结论由此获正面实测支撑**。详见 `stages/STAGE25-STRONGPIF-REALAPP-L1L4-20261128`。

> **2026-11-28 增补（frida 深挖）**：frida 实测补全机理链——㈠ L7 `DeviceSecuritySdk`→`libcdssdk.so`(商业 RASP)跑 qemu/su/`/proc/self/maps` 扫描；㈡ L6 DroidGuard 读 `verifiedbootstate`/`vbmeta.device_state`/`flash.locked`（本机**全空**，真机=green/locked/1）；㈢ 逆出 `GS`=x-cp-s 生成器、`E` 把 `model` 加密进 c4、`SI2/L2`=c7 公钥；㈣ **受控实验**：hook `E` 把 model 伪装成 SM-S918N 后 `/v3/categories/home` **仍 403** ⇒ x-cp-s 的 model 非门禁、L6 为唯一封顶墙。详见 `captures/frida-envdetect-20261128/ENV-DETECTION.md`。
>
> 生成 2026-11-26 11:05，最后更新 2026-11-28 (UTC+8)。阶段十五完整内容见 **[`DISCOVERY-20261126.md`](stages/DISCOVERY-20261126.md)**。
> 目标：Coupang Android (`com.coupang.mobile` 9.5.1) 商品/促销数据采集可行性 · 样本设备 Xiaomi MI 8（定制 Android 15 / SDK 35，CTS 指纹不符）

---

## 一、结论速览

| 任务 | 状态 | 说明 |
|---|---|---|
| 1. 安全措施分析 | ✅ | 三层模型：Akamai 指纹 / 网关**路由级**准入 / 业务参数；native 层全解 |
| 2. 下发机制识别 | ✅ | 服务端驱动 UI（SDP + RDS）；280 endpointId + 23 pageId + intro `sid` 会话 |
| 3. 采集方案设计 | ✅ | 签名/会话/指纹/代理/限速，见 REPORT §6；**新增 brand-shop 匿名批量路线** |
| 4. PoC | ✅（8/9 字段） | 首页 feed + **brand-shop 分页**已打通，未登录可批采商品；仅"卖家"仍需 PDP |

**一句话（2026-11-27 修订）**：密码学层与协议层已彻底打通（签名可自签、
首页与**翻页**均可 200、**brand-shop 路由可匿名分页取商品全字段（除卖家）**）。
真正被拦的高价值路由（SDP/PDP / PLP 入口 / 搜索 / 类目首页 / sections）的根因**已坐实**：
**不是登录态，而是设备硬件完整性门禁（Play Integrity `STRONG_INTEGRITY` + 硬件 Key Attestation）**——
模拟器/改机设备拿不到 Google 背书的 STRONG verdict，故一律 403。这是硬件信任层，软件不可绕（详见 `SECURITY-MODEL-20261127`）。

---

## 二、关键成果（可直接复用的东西）

### 2.1 两个签名头都已还原
| 头 | 机制 | 状态 |
|---|---|---|
| `X-Signature` | `SHA-256(时间戳 + PCID 末位数字个字符)`；时间戳 = 本地时钟 + `COUPANG_TIME_DEVIATION` | ✅ 真机 17/17 逐条比对通过，**可离线计算** |
| `x-cp-s` | 14 段 canonical 的签名（native ECDH+AES-GCM 产出） | ✅ 已还原 canonical 规则 |

**canonical 规则（关键）**：
```
method | host | path(含 query) | coupang-app | x-coupang-font-scale | x-coupang-app-request
       | x-cp-app-req-time | x-coupang-target-market | x-coupang-app-name | x-cp-app-id
       | x-cmg-dco | x-coupang-origin-region | x-coupang-accept-language | Authorization
```
- **path 必须含 query**（App 原实现用 `encodedPath()` 漏了 query）
- **算法版本必须是 1.1.0**（App 原实现硬编码 `1.0.0`）

### 2.2 让重打包 App 恢复正常（已验证）
两个补丁，见 `tools/probe-smali/`：
1. `SignatureSdkFacadeImpl.smali` → `e()` 把 `encodedQuery()` 拼回 path
2. `SignatureSdkFacade$Abstract.smali` → `getAlgorithmVersion()` 返回 `1.1.0`

效果：App 自身 `pages/32/home/main` 从恒定 **403** 变为 **200 / 137,642 B**。

### 2.3 端到端可用的调试链路（v26 探针）
| 通道 | 作用 |
|---|---|
| `CPNET` | 每个请求的 URL + 全部头（拦截器前） |
| `CPWIRE` | 拦截器后的**线上报文**（含 `x-cp-s`） |
| `CPSIGPATH` | 签名时实际使用的 host + path（验证补丁是否生效） |
| `CPBODY` | 探针请求的响应体（分块，2000 字符/段） |
| `CPDUMP` | **App 自身**所有响应体（分块）→ 定位到具体失败 URL |
| `CPPROBE` / `CPCID` | 现取签名 / 读 PCID |
| 代理支持 | `--es ph/pn/pu/pp` + `ProxyAuth`（支持 Basic 认证） |

---

## 三、已排除的假设（每条都有对照实验）

| 假设 | 结论 | 证据 |
|---|---|---|
| TLS 指纹（Akamai） | 否 | `curl_cffi impersonate=chrome` 可通过 |
| 证书固定 | 不存在 | 全库 `CertificatePinner` 0 命中，NSC 无 pin-set |
| 重打包被识别 | 否 | 原版 Play 签名包同样 403 |
| 地理 IP | 否 | 日本/中国/韩国机房/韩国移动（SKT/KT/LGU+）全试过 |
| 请求头缺失 | 否 | 放行与拦截的请求头逐字段 diff，只差一个无意义 `baggage` |
| 参数错误 | 否 | 10 组变异（含 itemId/vendorItemId）全 403 |
| 登录要求 | 否（含高价值路由） | 首页/翻页未登录即 200；SDP 登录也 403（根因是设备证明，非登录态） |
| 设备会话（euid）| 否（已更正） | 早先误判；手填 euid/改 view-name/改版本/正版包 → 全仍 403，euid 为空是匿名正常现象 |
| 数据中心 vs 住宅 IP | 否 | 真韩国移动 IP(SKT/LGU+) + 新 sid，SDP 仍 403（STAGE23） |
| **设备硬件完整性** | **是（根因）** | Play Integrity STRONG 只能真机产出；模拟器 DEVICE 级 + 改机伪造锁态均被 TEE/Google 揭穿 → 403 |

---

## 四、当前阻塞点（**根因已坐实：设备硬件完整性门禁**）

> ✅ 定论（2026-11-27，经 ADJUDICATION 真机侧 + STAGE23 模拟器侧双向确认）：
> 403 的根因是 **设备硬件完整性门禁**，不是 euid/登录/IP/签名。证据链：
> - **否证 euid/登录**：手填 euid、改 view-name、改版本、正版包、登录态 → 全仍 403；euid 为空是匿名正常现象。
> - **否证 IP**：真韩国移动 IP(SKT/LGU+) + 新 sid → 仍 403（STAGE23）。
> - **否证 c7 证明**：`x-cp-s` 的 c7 是 91B 裸签名公钥、无证书链，服务端无法凭它验硬件（STAGE23）。
> - **坐实硬件证明**：真机 `setAttestationChallenge` 的 TEE RootOfTrust 揭穿伪造锁态(ADJUDICATION)；
>   App 用 **Play Integrity Standard API**，模拟器只能到 `DEVICE` 级，SDP 要 **`STRONG_INTEGRITY`**(STAGE23)。
> - **门禁通道**：Play Integrity(`play-fe.googleapis.com`) + RKP(`remoteprovisioning.googleapis.com`) + Incognia(`*.incognia.com`)。

**已证实的事实**（可复现）：
```
同一套头、同一个 x-cp-s、同一时刻：
  pages/32/home/main            → 200（137 KB）
  endpoints/2333 (PDP)          → 403 rand
  pages/1/link-categories/*     → 403 rand
  pages/43 (search-home)        → 403 rand
```
⇒ **端点级准入**，与签名/IP/版本/参数/重打包均无关。
**已证实（2026-11-27）**：这个"端点级准入"看的是**设备硬件完整性**（Play Integrity STRONG + 硬件 Key Attestation），高价值路由要 STRONG verdict，模拟器/改机给不了。

实测复现（原版包，非重打包）：
```
ProductListRedesignActivity 能打开，但内容报 "The network connection is not working"
日志：endpoints/1/recommendation/feeds → 403
      pages/1/link-categories/components/208725 → 403
```

**不是签名、不是 IP、不是重打包、不是参数** —— 是**路由级准入**（见阶段十五）。

---

## 五（新）、当前可跑的一键采集路径（本机、未登录、无需换机）

```bash
source /Users/test/.dsh/skills/android-reverse-engineering/scripts/env.sh
cd work/coupang

# 0) 设备在线即可：签名用真机 oracle 现取，请求在主机侧发
adb devices

# 1) 门禁矩阵（30 条路由，产出 evidence/route_matrix_v2.json）
python3 tools/route_matrix.py

# 2) 首页 feed 20 页 + 抽卡片
python3 tools/collect.py 20
python3 tools/extract_cards.py caps/pages

# 3) brand-shop 批量采商品（分页 + 结构化价格/选项）
CP_SID=$(python3 -c "
import sys;sys.path.insert(0,'tools')
from hfetch import build_headers,sig_for
from curl_cffi import requests as creq
p='/v3/intro?isSimpleCategory=true&executeType=N'
s=sig_for(p);h=build_headers(p);h['x-cp-s']=s.split('|',1)[1].strip()
print(creq.get('https://cmapi.coupang.com'+p,headers=h,impersonate='chrome').json()['rData']['sid'])" ) \
  python3 tools/brand_shop.py "나이키" 5
```

实测吞吐：每页 20 卡，3 品牌 7 页 = 140 卡 / 约 2 分钟（含签名 oracle 的 ~3 s/次）。

---

## 六、换机后的一键执行路径（补齐"卖家"字段用）

> ⚠️ 修订：补"卖家"字段需打通 SDP，而 SDP 门禁 = Play Integrity **STRONG**。
> **登录和模拟器都不解**（登录也 403；模拟器只能到 DEVICE 级）。必须一台
> **出厂锁定、未 root、未改机、Play 认证的干净实体真机**（天然过 STRONG）。备妥真机后：

```bash
# 1) 装探针包（保持 macOS 侧的 keystore 一致）
adb install-multiple -r artifacts/probe_signed28.apk \
  artifacts/split_config.arm64_v8a.apk artifacts/split_config.xxhdpi.apk

# 2) 取会话/签名并抓一轮完整数据
python3 tools/probe2.py            # 探针助手（fetch/sig_for/logcat_since）
python3 tools/poc_collect.py --live --serial <serial>

# 3) 若需代理
export QP_KEY=qp_live_xxx
python3 tools/qp_kr_proxy.py --serial <serial>
```

预期：`endpoints/2333/*` 与 `pages/1/link-categories/*` 转为 200
（参数用 brand-shop 拿到的真实 `productId/itemId/vendorItemId`，**不要再猜 id**），
`poc_collect.py` 即可输出题面全部 9 个字段。

---

## 七、遗留与风险

| 项 | 说明 |
|---|---|
| `x-cp-s` 的 s1 算法 | 不解（native 内 ECDH 派生密钥），依赖设备现取；不影响采集（探针即取） |
| 高价值被拦路由的依据 | **已坐实=设备硬件完整性(Play Integrity STRONG + Key Attestation)**；签名/头/参数/IP/重打包/版本/view-name/sid/登录态均已排除 |
| 品牌枚举 | App 内无品牌列表路由（已确认），brand-shop 需外部品牌种子 |
| 代理池质量 | QuantumProxies KR 移动成功率约 30–40%，需重试 |
| 复现成本 | 需保留 `full_dec/`（1.4 GB）才能重打包；**主机侧管线只需要探针 APK，不需要 `full_dec/`** |
