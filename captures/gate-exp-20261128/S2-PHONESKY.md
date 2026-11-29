# S2 结项：同机「真 Play 商店 + keybox + 型号伪装」对照（2026-11-28）

## 目的
把 S1 缺的那一半补上：让**同一台设备同时具备**
①真 Phonesky（能签 Play Integrity 令牌）②伪造的 TEE attestation（TEESimulator keybox + PIF）
③真实机型属性（cpspoof 模块）④KR 出口 ⑤全新身份（`pm clear`），再打 SDP。

## 做法
1. 从 `strong`（google_apis_playstore）拉真包：`/product/priv-app/Phonesky/Phonesky.apk`（71 MB，35.6.11）
2. `nolicense.zip`：`mount -t tmpfs` 遮掉 `/product/app/LicenseChecker`（假 com.android.vending）
3. `phonesky.zip`：把真 Phonesky 放进 `/system/priv-app/Phonesky/`，并带 `privapp-permissions-vending-research.xml`
   （从 playstore 镜像的 `privapp-permissions-google-p.xml` 抽出 com.android.vending 的 37 项权限）
   + `resetprop ro.control_privapp_permissions log` 防开机失败
4. 逐级验证（第一次装成 /data 用户应用时崩在 `SecurityException: need MANAGE_USERS or CREATE_USERS`，
   证明必须 priv-app；改 priv-app 后正常）

## 结果
Play Integrity 链路**首次在 coupangplay 上打通**：
```
PlayCore: ServiceConnectionImpl.onServiceConnected(com.android.vending/…ExpressIntegrityService)
PlayCore: OnWarmUpIntegrityTokenCallback : onWarmUpExpressIntegrityToken
```

但 SDP 仍然 403：
```
15:59:47  CPHTTP  403  {"rand":"B06CC07A_..._118.235.6.166","rCode":"RET9999"}
16:00:00  CPHTTP  403  {"rand":"A31DED6B_..._118.235.6.166","rCode":"RET9999"}
```
同设备同会话对照：
```
15:01:13  CPHTTP  200  /v3/intro  {"rCode":"RET0000","rData":{...}}
```

## 当前四台/四态的横向对比

| 环境 | Play Integrity | SDP |
|---|---|---|
| coupangplay 原始 | 令牌签不出（LicenseChecker 桩） | 403 |
| coupangplay + 型号伪装 | 同上 | 403 |
| **coupangplay + 型号伪装 + 真 Phonesky(priv-app) + keybox + PIF** | **warmUp 成功** | **403** |
| strong（Play 认证镜像，无账号） | warmUp 成功，verdict = `NO_INTEGRITY` | 403 |

SPIC 在本机的 classic API 路径仍报 `-6 GMS not available`（见截图），standard API 只有 App 内部能观测。

## 判读
能靠软件控制的维度已经全部打满：真商店 + 可签发令牌 + 伪造 attestation + 真机型号 + 新 PCID + KR IP + 正确签名，
依旧 403。剩下的只有两类不可软件伪造的东西：
1. **Google 侧真实 verdict**（需认证设备 + 账号；模拟器拿不到 DEVICE/STRONG）
2. **本机检测面**：`DeviceHelper` 还会查 frida/xposed/substrate、`/proc/self/maps`、`http.proxyHost`；
   本机装着 Zygisk Next + PIF + LSPosed，这些标志无法与 keybox 同时清零

## 现场状态（可回滚）
```
/data/adb/modules/cpspoof    型号伪装
/data/adb/modules/nolicense  遮蔽 LicenseChecker 桩
/data/adb/modules/phonesky   真 Play 商店 priv-app + 权限白名单
```
移除任一：Magisk → Modules → 对应条目 → Remove，或 root 下 `rm -rf /data/adb/modules/<id>` 后重启。
