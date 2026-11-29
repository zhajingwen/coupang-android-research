# STAGE23 证据摘录（2026-11-27, UTC+8）

环境：Google Play 认证模拟器 `emulator-5554`（AVD `coupangplay`，Android 14，arm64-v8a，**非 root**），
Coupang `com.coupang.mobile` 9.5.1 探针包（CPNET/CPWIRE/CPDUMP/CPSIGPATH 仪器在跑）。
出口：mihomo（brew 1.19.34）→ 上游韩国移动住宅代理。模拟器 `settings put global http_proxy 10.0.2.2:7899`。

---

## 1. 韩国代理解「未登录首页」（之前非韩 IP 卡启动页）

- 非韩 IP：启动页弹 `Network connection is not working.`（见 README 旧结论）。
- 韩国 IP（G-Core 数据中心 109.61.127.216 / 后换 SK Telecom 移动 211.234.196.46）：
  未登录主页、banner、分类入口、**瀑布流商品卡全部正常**（截图 01/02/04）。
- 点瀑布流卡片 → 跳 `com.coupang.mobile/.domain.sdp.presentation.view.ProductDetailActivity`（UI 成功）。

## 2. SDP 详情页数据 403（截图 03）

两个接口稳定 403：
```
/modular/v1/endpoints/2333/sdp/v2/platform/products/{id}   rc=403
/modular/v1/pages/47/sdp-atf-ads/{id}/0                      rc=403
```
403 响应体（CPDUMP）：
```json
{"rand":"58CF43C2_07049085_1795730564629_109.61.127.216","rCode":"RET9999","rMessage":"시스템 오류 발생"}
```
对照：同会话同 IP，埋点 `/v3/abtest/tracking` = `{"rCode":"RET0000","rMessage":"성공"}`，首页 feed 成功
→ **门禁是接口级，非全站封 IP**。

## 3. 否证「IP 风控」：真韩国移动 IP + 新 sid 仍 403

- 上游换 quantumproxies 韩国**移动**IP：实测出口 = **SK Telecom (AS9644, 首尔江南 211.234.196.46)** /
  **LG U+ (AS17853, 仁川)**，真移动运营商。mihomo 日志确认 `cmapi.coupang.com:443 ... using KR[KR-mobile]`。
- `pm clear` 冷启动，全程移动 IP 下 `/v3/intro` 新建 `sid=bc265b95...`（排除陈旧 sid）。
- 结果：首页 feed ✅、SDP 仍 **403** → **真移动 IP 一样被拒，否证数据中心 IP 风控假设**。

## 4. 否证「c7 硬件密钥证明」：c7 是裸公钥、无证书链

解码 `x-cp-s`（base64 → k=v&...）：
```
c1=1  c2=1.0.1  c3=<ts>  c4=<164B 加密 blob,native 生成>
c5=com.coupang.mobile  c6=9.5.1
c7=MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE...   (91B SPKI 裸 P-256 公钥)
c8=<滚动设备id,如 1k8cvfuvr,每请求变>  c9=<递增计数>
s1=<44B 签名>  s2=1.1.0  s3=<..>  s6=<88B 签名>
```
c7 DER 头：`3059301306072a8648ce3d020106082a8648ce3d03010703420004...`
= 标准 SubjectPublicKeyInfo（id-ecPublicKey + prime256v1 + 未压缩点），**无 X.509 证书、无 attestation 扩展（无 OID 1.3.6.1.4.1.11129.2.1.17）、无证书链**。
⇒ 服务端凭裸公钥**物理上无法验硬件背书**；且 c7 对所有路由相同（feed 也用）→ **不可能是 SDP 独有的 403 触发器**。

## 5. 真门禁走「带外独立通道」（mihomo 流量实锤，不在 Coupang 业务 header）

```
play-fe.googleapis.com / play.googleapis.com     ← Play Integrity（Google 签 verdict）
remoteprovisioning.googleapis.com                 ← RKP 远程密钥供应（硬件 attestation key）
service2.us.incognia.com / service4.us.incognia.com ← Incognia 第三方设备指纹反欺诈（新发现）
entrance.coupang.com / mercury.coupang.com        ← Coupang 自家风控聚合
```

## 6. 因果隔离：掐断 Incognia，SDP 仍 403

mihomo 规则 `DOMAIN-SUFFIX,incognia.com,REJECT` + `pm clear` 新会话：首页正常、**SDP 仍 403**
→ Incognia 非单点充分条件。

## 7. 零成本定死级别：Play Integrity Standard，模拟器只能 DEVICE 级

logcat（全进程）：
```
PlayCore: StandardIntegrity : warmUpIntegrityToken(66360326126)
PlayCore: StandardIntegrity : ServiceConnectionImpl.onServiceConnected(...ExpressIntegrityService)
PlayCore: OnWarmUpIntegrityTokenCallback : onWarmUpExpressIntegrityToken   ← 成功回调，无 error
rkpdapp / RemoteProvisioningService : Key requested for IRemotelyProvisionedComponent/default, keyId: 10195(Coupang)
keystore2 : Calling get_rkpd_attestation_key() ...
```
- app 用 **Play Integrity Standard API**，token 在模拟器**能生成**（warmup 成功）。
- 模拟器是 **Google Play 认证镜像**（原生过 DEVICE 级），却 SDP 403
  → **Coupang 要求 verdict 级别 > DEVICE，即 `MEETS_STRONG_INTEGRITY`**。
- STRONG 需真实 TEE 硬件背书 + 锁 bootloader + 验证启动 GREEN → 模拟器原理给不了。

---

## 复现要点

- 订阅 `sub-1.smjcdh.top/...&token=...`：**UA 必须 `clash-meta`** 才返回真实节点（默认 UA 给占位节点）。
- 韩国移动 IP：quantumproxies `mobile-as.quantumproxies.io:8080`，user 形如
  `<acct>-country-kr-type-mobile-sid-<SID>-ttl-10m`，pass 短效（10m，会过期需向来源重取）。
- mihomo 配置见同目录 `mihomo-kr.config.yaml`（含 vless/anytls/http-upstream 三类韩国出口，
  KR 组默认选移动 upstream）。
- 模拟器全局代理：`adb -s emulator-5554 shell settings put global http_proxy 10.0.2.2:7899`
  （恢复：`... settings put global http_proxy :0`）。
