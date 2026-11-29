# S1 结项：设备型号伪装对照实验（2026-11-28, UTC+8）

## 目的
分离「服务端判别的是不是 `coupang-app` 头里的机型/设备画像」这一维度
（对应分析清单第 1 条：头里直接写着 `sdk_gphone64_arm64`）。

## 做法（coupangplay / emulator-5554）
1. 构造 Magisk 模块 `cpspoof.zip`（仅 `post-fs-data.sh` + `service.sh`，用 `resetprop -n` 覆盖属性）
2. Magisk → Modules → Install from storage 安装 → 重启
3. `pm clear com.coupang.mobile`（换全新 PCID / 新会话）
4. 用探针广播（App 自身 OkHttp + 自身签名栈）打 SDP

## 属性生效确认
```
ro.product.model           SM-S918N
ro.product.brand           samsung
ro.product.manufacturer    samsung
ro.product.device          dm3q
ro.build.fingerprint       samsung/dm3qksx/dm3q:14/UP1A.231005.007/S918NKSS4CXH1:user/release-keys
```
线上头同步变化（native 签名 SDK 读的是同一批属性）：
```
coupang-app: COUPANG|Android|14|9.5.1||<fcm>|<uuid>|Y|SM-S918N|...
```

## 结果：仍然 403
```
14:46:02  CPHTTP  403  {"rand":"B36A31D8_71255413_1795844763376_118.235.66.148","rCode":"RET9999"}
14:46:27  CPHTTP  403  {"rand":"97327C35_54712546_1795844787939_118.235.66.148","rCode":"RET9999"}
```
同设备、同会话、同头的对照组：
```
14:46:46  CPHTTP  200  /v3/intro  {"rCode":"RET0000",...}
```

## 判读
- 机型/设备画像字符串**不是**判别依据（`sdk_gphone64_arm64` → `SM-S918N` 后结果不变）。
- 也再次确认：不是网络、不是签名（200 对照组）、不是重打包、不是会话。
- 排除清单更新：**设备型号维度 ❌**

## 剩余候选（两条，均需外部条件）
1. **设备信任态**：Play Integrity verdict / Key Attestation 是否被服务端采信。
   - coupangplay：Phonesky 是 LicenseChecker 桩，令牌签不出来 → 无法在此机验证
   - strong（Play 认证镜像）：令牌能签，但 verdict = `NO_INTEGRITY`（未登录 Google 账号）
2. **第三方设备风险画像**（Incognia）：SDK 独立上报，服务端按 device id 拉取评分

## 模块卸载（一键）
```
adb shell "rm -rf /data/adb/modules/cpspoof"   # 需 root 执行，或用 Magisk → Modules → Remove
```
