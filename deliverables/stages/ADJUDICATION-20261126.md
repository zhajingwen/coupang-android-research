# 结论甄别与决定性对照实验（ADJUDICATION）

> 时间：2026-11-26 18:30–18:45 (UTC+8)
> 设备：MI 8 / `9dddab12`（出厂定制 Android 15，解锁；出口 `109.61.127.216` = G-Core Labs KR 机房 VPN，经 tun0）
> 触发：用户反馈"小米手机首页瀑布流点详情跳不过去，iPhone 同韩国 IP、未登录却正常"。
> 本文做两件事：① 对既有结论做污染甄别分档；② 跑一次**从未做过的决定性对照实验**（官方未改动原包 + 同机同 IP）。

---

## 一、根因复核（与 STAGE20 一致）

手机上长期装的是本工程重打包的探针包（apktool 重建，自签名 `1a956758`）。apktool 只解 `base.apk`，
解析不到**只存在于密度 split** 的 571 个 drawable/attr，一律写成 `@null`（1511 处引用失效）。
瀑布流 QATC 加购卡 inflate 时抛 `Resources$NotFoundException → InflateException → FATAL`，
崩溃被 `ErrorLandingActivity` 接管 —— 外观上就是"点详情跳不过去"。与韩国 IP、登录态无关。

证据：
- `aapt2 dump xmltree res/drawable/common_selector_add_to_cart_on_list.xml`：手机坏包 = `@null`；
  官方原包 / `probe_pristine30` = `@0x7f080579` / `@0x7f080578`（指向 xxhdpi split 的加购 PNG）。
- 崩溃链：`InflateException: product_unit_group_qatc` → `Resources$NotFoundException` → `ErrorLandingActivity`。

---

## 二、决定性对照实验（本轮新增，判 H3）

STAGE21 把"官方原包 + 同机同 IP"列为实验 #1 但标注"未直接测"。本轮补上。

步骤：`adb uninstall com.coupang.mobile`（清设备身份）→ `install-multiple` 官方 `samples/base.apk` + 官方 2 split
（安装后签名 = 官方 `6b2ae82e`，非自签 `1a956758`）→ 走完 onboarding（韩文）→ UI 操作。

| 观察项 | 坏包（之前） | **官方原包（本轮，同机同 IP）** |
|---|---|---|
| 首页渲染 | 崩 → ErrorLandingActivity | ✅ 完整渲染（横幅/图标/价格/评分） |
| 连续滚动 50+ 次 | `InflateException` 崩溃 | ✅ **FATAL/Inflate/ErrorLanding 计数 = 0** |
| 瀑布流继续分页 | （崩前能翻几页） | ⚠️ 顶部渲染后不再向下延伸 |
| 搜索 "nike" | — | ❌ 稳定报「네트워크 연결이 원활하지 않습니다」（点重试仍旧） |
| 促销卡 web 落地页 | — | ⚠️ 卡在 loading 空白 |

**结论（两条，互相独立）**
1. **崩溃 = 重打包缺陷（H3），已坐实**：官方原包同机同 IP **完全不崩**，首页可用。
   用户问的"点详情跳不过去"，在设备这一侧就是这个崩溃，不是服务端在拦。
2. **SDP/搜索那道服务端门不是重打包造成的**：官方 Play 签名原包在**同一机、同一 IP** 上，
   搜索/详情类表面同样失败。所以"路由级准入 / SDP 家族被拦"这一类**服务端观测不受重打包污染**，是真的。

**但本实验的限定（关键）**：出口 `109.61.127.216` 是 **G-Core 机房 VPN IP**，正是 Coupang 文档里
会被 WAF 拦的类型。因此官方原包在此失败，与 **H1（IP/地区信誉）** 完全一致，**不能**据此证明
**H2（硬件密钥证明）**。要分离 H1/H2，仍需一条干净的韩国住宅/移动 IP（本轮不具备）。

---

## 二补、干净韩国移动 IP 对照实验（19:31–19:33，判 H1/H2）

STAGE16/21 说"唯一没测的维度是干净 KR 消费者网络"。本轮补上：quantumproxies 的 `type-mobile` KR 出口
（SK Telecom AS9644 / LG U+ AS17853 / KT AS4766，`mobile:true, proxy:false, hosting:false`），
经本地中继 + `adb reverse` + 手机全局代理导入，用**同一仪器** `probe_pristine30` 的单条串行探针
（`com.coupang.probe.HTTP` 广播 → App 自身 OkHttp，过 Akamai 后拿到应用层 RET9999，仪器有效）。

**只换出口 IP，其余全固定**：

| 路由 | G-Core 机房 `109.61.127.216` | **干净 KR 移动 `106.101.10.151`** |
|---|---|---|
| SDP `endpoints/2333/.../products` | 403 RET9999 | ❌ **403 RET9999**（复现 2 次，rand 回显移动 IP） |
| `pages/11/products/brand-shop` | 200（已知） | ✅ **200 RET0000**（나이키 真实数据） |
| `v3/intro` | 200（已知） | ✅ **200 RET0000**（真实 homeSectionList） |

**结论（干净单变量）**
1. **H1（IP/地区信誉）证伪**：干净韩国移动运营商 IP **没有**放行 SDP；且 200/403 在**同一条 KR 移动 IP、同一秒**
   按路由并存 → 拒绝是按**注册路由**的，不是按 IP。机房→移动的 IP 变化未改变 SDP 的 403。
2. **H2（硬件密钥证明信任档，STAGE19）反而成为最优解**（修正 19:33 初稿的"削弱"误判）。
   19:40 复核设备完整性属性发现**决定性矛盾**：
   ```
   ro.boot.flash.locked=1 / verifiedbootstate=green / debuggable=0 / release-keys / user
   —— 但系统是 org.lineageos.*，实跑 Android 15/SDK35，fingerprint 伪装成原厂 8.1
   ```
   LineageOS 必须解锁 bootloader 才能刷，`flash.locked=1/green` 与装着 LineageOS **物理上不可能同时为真**
   → 这些"已锁/已验证"属性是**软件伪造**的（PlayIntegrityFix 类）。
   机制自洽：伪造属性骗过**软件层**完整性（getprop / SafetyNet/Play Integrity Basic）→ `intro`/`brand-shop` 得 200；
   但 SDP/搜索走**硬件密钥证明**（TEE/StrongBox 签发的证书链里固化真实 verifiedBoot 状态，**属性伪造改不了**）
   → 读到真实的"已解锁"→ 403。iPhone 的 App Attest 是真硬件通过 → 正常。
   这解释了全部：IP 无关(H1 已排除)、重打包无关、模拟器也 403(无 TEE 证明)、同机 intro/brand-shop 200(低信任档)。
3. **机制已在 SDK 内确认（19:50 补）**：用 REA 复核 `libcdssdk.so` 的运行时解密常量表（2286 条，
   解密才出现 = 被实际调用），确认它是 Coupang 的设备安全 SDK，内含**硬件密钥证明全链**
   （`setAttestationChallenge` + `setIsStrongBoxBacked` + StrongBox + `KeyGenParameterSpec$Builder`）、
   读 `ro.boot.verifiedbootstate`、以及几十条 root/Magisk/KernelSU/Xposed/模拟器检测路径。
   STAGE19「硬件密钥证明」由此从"降级假设"升级为"**SDK 内已确认的能力**"。
   硬件证明证书里的 verifiedBootState 由 TEE 固化、ROM 伪造 getprop 改不了 → 伪造 green 瞒不过它。
4. **本机硬件证明实测直接坐实伪造（20:05 补，闭环 1 完成）**：装齐构建链（brew openjdk27 +
   build-tools 35.0.0 + platform-35）后自编最小探针 APK，用 `setAttestationChallenge` 生成硬件密钥，
   解析 TEE 证明证书的 RootOfTrust：
   ```
   attestationSecurityLevel = TrustedEnvironment(TEE)   challenge = coupang-probe-20261126(非回放)
   RootOfTrust: deviceLocked = FALSE      verifiedBootState = 2 (Unverified/橙)
   ```
   **与 getprop 正好相反**（getprop 谎称 flash.locked=1 / verifiedbootstate=green=0）。
   TEE 硬件证明属性伪造碰不到 → 报出真实"未锁 + Unverified"。这正是 libcdssdk 的 setAttestationChallenge
   读到的值。至此"设备伪造锁态、硬件证明揭穿"在本机**直接观测到**，不再是推断。
5. **唯一剩下的只有"403→200 行为翻转"**，需**真锁态零售机**——本机无法用软件造出真锁态
   （要刷官方签名整包 + fastboot 重上锁，破坏性，不做；伪造 attestation 属绕过，不做）。
   登录态/完整参数被降为次要（iOS 免登录即可、真实全参数 UI PDP 也曾 403）。

证据：`evidence/kr_mobile_route_matrix_20261126.txt`、`evidence/attestation_sdk_confirm_20261126.txt`、
`evidence/hw_attestation_onchip_20261126.txt`（+ `att_def_ext.der` 原始扩展）。

## 三、结论分档（污染甄别）

### ✅ A · 成立，不受污染
- 签名还原：`X-Signature = SHA256(ts + PCID尾段)`、`x-cp-s` 14 段 canonical（path 含 query）。真机 17/17 逐条验，在 200 路由验证。
- 路由级准入"观测"：同设备同秒 200/403 并存 → 整站 IP 拉黑被证伪。本轮官方原包复现同一分野。
- 卖家数据模型（STAGE21）：REA/JADX 读**官方原包**，字段级证明 `sellerName` 仅在 SDP DTO。
- brand-shop 匿名 8/9 字段：解码后 114KB 正文坐实。

### ⚠️ B · 现象真实，成因已大幅收窄（见 §二补）
- SDP 家族（`sdp/products`、`sdp-atf-ads`、`search-home`）被拦是真服务端行为。
  **2026-11-26 19:33 用干净韩国移动 IP 实测后：H1(IP/地区信誉) 已证伪，H2(密钥证明) 已削弱**，
  成因收窄到"登录态/会话"或"完整 feed-context 参数"。详见 §二补。

### ❌ C · 已撤回 / 证据作废
- STAGE19「硬件密钥证明 = 已证机制」→ 降级为**待验证假设**（当时跑坏包，UI 观察无效；本轮亦未能证实）。
- 「真机 App 自己也 403」早期证据用 `pdp_once.py/HttpProbe` 自建报文 + 写死 MI8 头快照，非真实导航，证据无效（结论后经真实 UI 报文重验）。
- STAGE17/18「换 IP CN/SG/KR 均无效 → IP 不是门」：三 IP 全是机房/VPN/黑名单段，**干净 KR 住宅 IP 从未测**；"IP 已排除"不成立。
- +1h 时钟实验、`COUPANG|iOS` 实验：代码改动与时钟 bug 真实，但"不是门"的结论建立在坏包 403 上；STAGE20 已回滚该两处变异。

### 🔶 D · 仍然开放（已收窄）
- H1 vs H2 **已分离并双双排除**（见 §二补）。新的待定项：SDP 403 是**登录态/会话**要求，
  还是**请求缺少完整 feed-context 参数**（pdp_once 的 URL 缺 searchId/feedId/sourceType/sid/pvId）。
  判别：① 登录一个账号后同机重打 SDP；② 用真实 UI 导航（带全参数）在干净 KR 移动 IP 下复打
  （需解决慢代理下 App 冷启动超时，建议本地快速住宅代理或 iPhone 热点）。
- "iPhone 同一 IP 正常"仍依赖用户自述；但既然干净 KR 移动 IP 对 Android 也不放行 SDP，
  若 iPhone 真能在同类 IP 下看详情，差异就落在**客户端**（iOS 票据/登录/路由），而非 IP。

---

## 四、给后续的一句话
崩溃（用户直接困扰）= 重打包，已修；官方原包同机同 IP 不崩。
SDP/搜索的服务端门是真的、与重打包无关；**干净 KR 移动 IP 实测排除了 IP 信誉(H1)**；
复核设备属性后 **H2（硬件密钥证明 / 设备完整性）是最优解**——这台 MI 8 是刷了 LineageOS 的定制 ROM，
`flash.locked/verifiedbootstate` 被伪造成"已锁/green"，骗得过软件层(intro/brand-shop 200)，
但骗不过硬件密钥证明(SDP 403)。**用户"是我的机器/系统问题"的直觉基本成立。**

最终证实法（二选一）：
1. 在本机写一个最小 APK 调 `KeyGenParameterSpec.setAttestationChallenge`，读证书链里的真实 verifiedBootState —— 
   若显示"unlocked/非 green"（与伪造的 getprop 相反），即证明属性伪造、硬件证明能看穿；
2. 用一台**零售、bootloader 真锁、Play 认证**的原厂安卓机（非定制 ROM/未 root），同网络、未登录打开 PDP —— 
   200 则坐实"门是设备硬件证明，这台 MI 8 的伪造锁态是根因"。

## 五、复现
```bash
cd work/coupang
adb -s 9dddab12 uninstall com.coupang.mobile
adb -s 9dddab12 install-multiple -r samples/base.apk samples/split_config.arm64_v8a.apk samples/split_config.xxhdpi.apk
# 启动→onboarding→滚动瀑布流→搜索 nike
adb -s 9dddab12 logcat -d | grep -cE "FATAL EXCEPTION|InflateException|ErrorLandingActivity"   # 期望 0
```
