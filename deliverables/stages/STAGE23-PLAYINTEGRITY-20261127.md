# 阶段二十三：韩国代理打通未登录首页 + SDP 门禁精确定位到 Play Integrity STRONG

> 时间：2026-11-27（UTC+8）
> 环境：**Google Play 认证模拟器** `emulator-5554`（AVD `coupangplay`，Android 14，arm64-v8a，**非 root**）
> App：`com.coupang.mobile` 9.5.1（当前安装的是带 CPNET/CPWIRE/CPDUMP/CPSIGPATH 仪器的探针包）
> 出口：mihomo（brew 1.19.34）→ 韩国代理（先 G-Core 数据中心、后 SK Telecom/LG U+ 移动住宅）
> 证据：`captures/stage23_20261127/`（截图 01–04 + `evidence.md` + `mihomo-kr.config.yaml`）
> 本阶段与 STAGE22（MI8 真机真锁态 A/B，结果待执行）**互补**：STAGE22 从真机侧、STAGE23 从模拟器侧，
> 共同把 STAGE19「硬件密钥证明分档」这个**笼统假设**精确到了 **Play Integrity STRONG_INTEGRITY**。

---

## 〇、一句话结论

**韩国代理补齐了「未登录首页/瀑布流」的准入（非韩 IP 连启动页都加载不出）；但商品详情页 SDP 仍 403，
且经四重否证确认门禁在 `Play Integrity STRONG_INTEGRITY`（Google 签 verdict，模拟器只能到 DEVICE 级）——
这是模拟器与一切客户端 hook 都绕不过的原理性墙。要打开未登录 SDP 数据，只能用能过 STRONG 的真实未改机实体机或 iOS 真机。**

### 承接既有结论（勿当重复/矛盾）

`ADJUDICATION-20261126` 已在**真机侧**定下根因：IP 信誉(H1) 证伪（干净 KR 移动 IP 仍 403）、
硬件密钥证明(H2) 为根因（MI8 自编探针跑 `libcdssdk.so` 的 `setAttestationChallenge`，
TEE RootOfTrust 报 `deviceLocked=false / verifiedBootState=Unverified`，揭穿伪造锁态）。
**本阶段不推翻它，而是从模拟器侧 + Play Integrity 通道独立印证，并补三点新东西：**

1. **澄清 c7 ≠ 证明载体**：`x-cp-s` 的 `c7` 只是 91B 裸签名公钥（无证书链），硬件证明**不走 c7**；
   真正的证明走 **Play Integrity verdict + RKP + `setAttestationChallenge` 那把 keystore 密钥的独立通道**。
   （即 STAGE19 把「硬件证明」挂到 c7 上是错挂，根因方向对、载体认错。）
2. **把「硬件证明」精确到级别**：app 用 **Play Integrity Standard API**，模拟器（Google Play 认证镜像，
   原生过 DEVICE 级）仍 403 ⇒ Coupang 要的是 **`MEETS_STRONG_INTEGRITY`**。
3. **发现第三方风控信号 Incognia**（过去文档从未出现），并因果隔离证明其非单点充分条件。
4. 用**真韩国移动 IP + 新 sid** 在模拟器侧再次独立复现「IP 已证伪」。

---

## 一、韩国代理打通未登录首页（新打通的能力）

### 1.1 现象

- **非韩 IP**：启动页弹 `Network connection is not working. Please check your connection...`，主页加载不出。
- **韩国 IP**：未登录主页、banner、分类入口、**瀑布流商品卡（原价/折扣/售价/评分/로켓배송）全部正常**
  （证据截图 `01-home-feed-via-kr-proxy.png`、`02-waterfall-cards.png`）。
- 点瀑布流卡片 → 跳 `…/.domain.sdp.presentation.view.ProductDetailActivity`（**UI 跳转成功**）。

### 1.2 链路（可复现）

```
Coupang(app) → 模拟器全局 http_proxy=10.0.2.2:7899 → mihomo(宿主机) → 韩国出口
```
- mihomo 配置：`captures/stage23_20261127/mihomo-kr.config.yaml`（vless/anytls/http-upstream 三类韩国出口）。
- 订阅 `sub-1.smjcdh.top/...&token=…`：**UA 必须 `clash-meta`** 才返回真实节点（其它 UA 给 127.0.0.1 占位节点）。
- 模拟器设代理：`adb -s emulator-5554 shell settings put global http_proxy 10.0.2.2:7899`。

---

## 二、SDP 详情页 403（卡点）

点卡片后 `ProductDetailActivity` 打开，但内容加载失败，弹
`네트워크 연결이 원활하지 않습니다`（截图 `03-sdp-network-error-403.png`）。logcat 实锤两接口 403：

```
/modular/v1/endpoints/2333/sdp/v2/platform/products/{id}   rc=403
/modular/v1/pages/47/sdp-atf-ads/{id}/0                      rc=403
```
403 body：`{"rand":"…_<出口IP>","rCode":"RET9999","rMessage":"시스템 오류 발생"}`。
**对照**：同会话同 IP，`/v3/abtest/tracking` = `RET0000 성공`、首页 feed 成功 → 门禁是**接口级**。

---

## 三、四重否证：门禁不在 IP、不在 sid、不在 c7

| # | 假设 | 实验 | 结果 |
|---|---|---|---|
| 1 | 数据中心 IP 风控 | 换 G-Core（109.61.127.216，数据中心）| SDP 403，body 回显该 IP（一度疑似风控）|
| 2 | **IP 风控（升级）** | 换 **SK Telecom 移动 IP**（211.234.196.46，真运营商）| **SDP 仍 403 → 否证 IP 风控** |
| 3 | 陈旧 sid | `pm clear` 冷启动，移动 IP 下 `/v3/intro` 新建 sid | SDP 仍 403 → 否证 sid |
| 4 | **c7 硬件密钥证明** | 解码 `x-cp-s` 的 c7 | **c7 = 91B 裸 P-256 公钥，无证书链 → 否证** |

### 3.1 c7 否证详解（关键）

`x-cp-s` 解码后 `c7` DER 头 = `3059301306072a8648ce3d020106082a8648ce3d03010703420004…`
= 标准 **SubjectPublicKeyInfo**（id-ecPublicKey + prime256v1 + 未压缩点），**没有 X.509 证书、
没有 attestation 扩展（无 OID `1.3.6.1.4.1.11129.2.1.17`）、没有证书链**。

- Android Key Attestation 的产物必须是一条签到 Google 硬件根的**证书链**；请求里压根没传。
- 服务端**凭裸公钥物理上无法判断密钥是否硬件背书**。
- c7 由同一 native 生成器产出，**对 feed 和 SDP 都相同** → 不可能是 SDP 独有的 403 触发器。

⇒ STAGE19「c7 是证明公钥、SDP 卡硬件密钥证明」在**请求数据层面站不住**。x-cp-s 的本质是 native 自算的
ECDH/签名令牌（c4=164B 加密 blob、c8=滚动设备 id、s*=签名段），**不携带硬件证明**。

---

## 四、真门禁：Play Integrity + RKP + Incognia（带外独立通道）

mihomo 流量实锤 app 访问的风控域名（**这些 token 都不在 Coupang 业务请求 header 里**，是带外上报、
服务端按设备/会话关联）：

| 通道 | 域名 | 性质 |
|---|---|---|
| **Play Integrity** | `play-fe.googleapis.com` / `play.googleapis.com` | Google 签 verdict |
| **RKP 远程密钥供应** | `remoteprovisioning.googleapis.com` | 硬件 attestation 密钥 |
| **Incognia**（新发现）| `service2/4.us.incognia.com` | 第三方设备指纹反欺诈 SDK |
| Coupang 聚合 | `entrance.coupang.com` / `mercury.coupang.com` | 自家风控 |

### 4.1 因果隔离：掐 Incognia，SDP 仍 403

`DOMAIN-SUFFIX,incognia.com,REJECT` + `pm clear` 新会话 → 首页正常、**SDP 仍 403**
→ Incognia 非单点充分条件（门禁是多信号 AND，或主导信号另在）。

### 4.2 零成本定级：Play Integrity Standard，模拟器只能 DEVICE

全进程 logcat：
```
PlayCore StandardIntegrity : warmUpIntegrityToken(66360326126 / 634235088713)
PlayCore ... onServiceConnected(…ExpressIntegrityService)
PlayCore OnWarmUpIntegrityTokenCallback : onWarmUpExpressIntegrityToken   ← 成功，无 error
rkpdapp/RemoteProvisioningService : Key requested … keyId: 10195(Coupang)
keystore2 : get_rkpd_attestation_key()
```
- app 用 **Play Integrity Standard API**，**token 在模拟器能生成**（warmup 成功）。
- 模拟器是 **Google Play 认证镜像（原生过 DEVICE 级）**，SDP 却 403
  → **Coupang 要求的 verdict 级别 > DEVICE，即 `MEETS_STRONG_INTEGRITY`**。

---

## 五、最终判定：客户端无可用缺口（闭环）

门禁凭据 = **Play Integrity verdict（Google 签）+ RKP 硬件 attestation**，签名私钥在 Google / TEE 手里：

1. **伪造 verdict**：token 由 Google 私钥签，hook 改不了签名内容。
2. **服务端验签**：Coupang 服务端问 Google 验 verdict，伪造的高级别过不了验签。
3. **判定在服务端**：403 是服务端拿到「DEVICE 级不足」后拒的，**hook 客户端本地无效**（app 确实发了 SDP 请求，是服务端拒）。
4. **软信号已排除**：掐 Incognia 仍 403，c4/x-cp-s 非充分。

推论：
- **frida-gadget 对突破 SDP 无效** —— 只能再确认「DEVICE 级」这个已知事实。
- **Magisk + PIF 也救不了** —— PIF 最高伪造 DEVICE/BASIC（无硬件，伪造不了 STRONG）；而**认证模拟器原生 DEVICE 级都不够**。
- **STRONG_INTEGRITY 本质需要**：真实硬件 TEE 签名 + 锁 bootloader + 验证启动 GREEN。模拟器原理上给不了。

---

## 六、对题面/交接的影响

- **任务 1/2/3/4（8/9 字段）**：不受影响，未登录 feed + brand-shop 匿名批采仍成立（见 STAGE21 / DISCOVERY）。
- **「卖家」字段（第 9 项）需 PDP/SDP**：确认在模拟器上**无解**，门禁 = Play Integrity STRONG。
- **与 STAGE22 的关系**：STAGE22 的 MI8 真锁态 A/B 若执行，预期能正向验证「真机过 STRONG → SDP 200」；
  本阶段从模拟器侧给出了「DEVICE 级不足 → 403」的反向半证，两者拼出完整因果。
- **对 STAGE19 的修订**：「硬件密钥证明分档」方向正确，但**载体不是 x-cp-s 的 c7**（那是裸公钥），
  而是**带外 Play Integrity STRONG verdict + RKP**。

---

## 七、要真正打开 SDP 的路径（按可行性）

1. **真实未改机实体 Android 机**（bootloader 锁、Play 认证、不 root，能过 STRONG）+ 韩国代理 —— 最省事。
2. **iOS 真机**（App Attest 天然合格）。
3. 客户端绕过 —— **已闭环否证，不建议投入**。

> 复现命令与完整日志见 `captures/stage23_20261127/evidence.md`。
