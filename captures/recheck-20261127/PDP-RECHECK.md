# PDP 卡点复检（2026-11-27 17:35–17:45, UTC+8）

## 结论
**详情页仍然进不去**，症状与 STAGE21/23 完全一致：`ProductDetailActivity` 能打开，内容区弹
`Network connection is not working.`，两条 SDP 接口均 **403 `RET9999`**。

环境侧新投入的伪造组件（Magisk 31.1 + TEESimulator keybox + playintegrityfix）**已生效但仍不构成通路**，
因为 Play Integrity 令牌在本机**根本无法签发**。

## 复检方式（零新增侵入）
未安装新包、未改配置、未挂 frida；仅用已装探针包（`com.coupang.mobile` 自带 CPNET/CPWIRE/CPDUMP/CPSIGPATH）
在模拟器 UI 里点开一个普通商品卡。

## 现场证据

### 1. 路由级门禁照旧
```
/modular/v1/endpoints/2333/sdp/v2/platform/products/9787204758?...        → 403
/modular/v1/pages/47/sdp-atf-ads/9787204758/0?...                          → 403
{"rand":"D4418DF9_76196466_1795772475213_203.236.3.235","rCode":"RET9999"}
```
rand 内 IP = **203.236.3.235（SK Telecom, 首尔）** → L2 地理准入正常，403 不是 IP 问题。
同会话 `pages/32/home/main`、`endpoints/*` 首页模块 200（界面截图 home-feed-ok.png）。

### 2. 签名补丁在线
`CPSIGPATH host=cmapi.coupang.com path=/modular/v1/...?...`（**path 含 query**）→ 1.1.0 补丁生效。

### 3. 伪造的 Key Attestation 确实在跑
```
I TEESimulator: Using EC keybox keybox.xml; attestation cert serials ... 
I TEESimulator: Attestation patch levels for uid=10194: os=202611, vendor=20261105, boot=20261105
W KeyAttestation: new provisioning info: 5 = { 1: APPROVED, ..., 6: PHONE }
root 3925 zn-zygisk-companion64 playintegrityfix     ← PIF 模块在跑
```

### 4. 真正的缺口：Play Integrity 令牌签不出来（每次启动 3 次全失败）
```
I PlayCore: StandardIntegrity : warmUpIntegrityToken(66360326126)
W PlayCore: PhoneskyVerificationUtils : Play Store package certs are not valid. Found these sha256 certs: [GXWy8XF3vIml3_MfnmSmyuKBpT3B0dWbHRR_4cgq-gA].
W ActivityManager: Unable to start service Intent { act=com.google.android.play.core.expressintegrityservice.BIND_EXPRESS_INTEGRITY_SERVICE pkg=com.android.vending }: not found
I PlayCore: StandardIntegrity : Failed to bind to the service.
```
`pm path com.android.vending` → `/product/app/LicenseChecker/LicenseChecker.apk`
即该镜像的 "Play Store" 是 **LicenseChecker 桩**，不是 Phonesky：
- 证书是 AOSP test key（`GXWy8XF3…`），PlayCore 判非法；
- 未声明 `IntegrityService` / `ExpressIntegrityService`；
- `dumpsys account` → **Accounts: 0**（无 Google 账号）。

镜像本身：`sdk_gphone64_arm64-userdebug`，fingerprint `…:userdebug/dev-keys`。

## 判读
| 层 | 状态 |
|---|---|
| L1 Akamai 指纹 | ✅ 真 App 栈 |
| L2 出口 IP | ✅ SKT 首尔 203.236.3.235 |
| L3 X-Signature / x-cp-s | ✅ 补丁在线（CPSIGPATH 含 query） |
| L4 sid | ✅ 新下发 `bb3a4f2e…` |
| L6a Key Attestation（keybox） | ✅ 伪装成功（VERIFIED / APPROVED / PHONE） |
| **L6b Play Integrity 令牌** | ❌ **签发失败（无 Phonesky、无账号）→ App 无令牌可送 → 403** |

结论：卡点仍存在，且当前失败点**已经前移到"根本拿不到 Play Integrity 令牌"**，与 SDP 参数/签名/IP 无关。
下一步若不补 Phonesky + Google 账号，"伪造环境"再完善也到不了门前。

## 复现
```
am start -n com.coupang.mobile/.activity.SplashActivity
# 首页任意普通商品卡（非 LIVE 卡）→ ProductDetailActivity → 弹窗
adb logcat -d | grep -E "CPDUMP|PlayCore|Phonesky"
```
