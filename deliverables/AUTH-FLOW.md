# Coupang 登录态 / DPoP 逆向（Tier 2）

> 目标：把"登录"变成可复用的一步，而不是每次手工点。
> 结论先行：**登录后的请求无法在手机上"导出令牌搬到服务器"重放**，
> 因为 `DPoP` 证明必须用 App 内的 EC 私钥现签 —— 请求只能**在 App 内发出**。

---

## 1. 鉴权端点全集

`com.coupang.mobile.platform.member.authbridge.AuthEndpointPathSet$PreDefinedSet`

```
/modular/v1/endpoints/12594/api/v1/loginSession            创建登录会话（OAuth PKCE）
/modular/v1/endpoints/12595/api/v1/accessToken/action/exchange   授权码换 token
/modular/v1/endpoints/12619/api/v1/accessToken/action/generate   直接签发 token
/modular/v1/endpoints/12783/authenticate/login             账密登录
/modular/v1/endpoints/12819/social/securitycontexts        社交登录上下文
/modular/v1/endpoints/13080/passkey/authentication/options Passkey 登录
/v3/auth/login.pang  /v3/auth/logout.pang  /v3/auth/getAccessToken.pang
/v3/auth/reactive-login.pang  /v3/auth/webViewLogin.pang
```

`loginSession` 的入参（`OAuthBridgeImpl.createLoginSession`）：
```
authorizationCode : String
state             : String
codeVerifier      : String      ← PKCE
```
⇒ 标准 **OAuth 2.0 + PKCE**，必须由真实登录页产生 `authorizationCode`，无法离线拼。

实测（未登录）：`GET 12594` → `200 {"rCode":"RET9999","rMessage":"시스템 오류 발생"}`
（网关放行、业务报参数缺失）

## 2. Token 模型

`com.coupang.mobile.platform.member.cache.OAuthToken`
```
accessToken  refreshToken  nonce  tokenType("Bearer")  accessTokenHash
```

返回码（`NetworkConstants$ReturnCode`）：

| 码 | 含义 |
|---|---|
| `RET4003` | **需要登录** |
| `RET0005` | token 非法/过期 |
| `RET0004` | 头信息非法 |
| `RET9999` | 通用系统错误（参数/会话缺失时最常见） |

## 3. DPoP：为什么令牌搬不走

`DpopRewriteInterceptor`：请求若带 `Authorization`，就把 `(Request.Builder, authHeader, url)`
交给 `DpopAuthSchemeProvider` 重写，`DpopProofBuilder` 生成证明：

```
header : {"typ":"dpop+jwt","alg":"ES256","jwk":{"kty":"EC","crv":"P-256","x":"…","y":"…"}}
payload: {"jti":"<uuid>","htm":"<METHOD>","htu":"<完整URL>","iat":<ts>,"ath":"<b64url(SHA-256(access_token))>"}
签名   : ES256，私钥由设备 keyManager 持有
```

关键点：
- `htu` 绑定**完整 URL**（含 query）⇒ 一个证明只能用于一个请求
- `ath` 绑定 access token 哈希 ⇒ 换 token 必须重新签
- 私钥不可导出 ⇒ **服务器侧无法伪造 DPoP 头**

⇒ 结论：登录后的数据请求**必须从 App 内发出**（或在能导出私钥的 root 环境里重现）。

## 4. 探针 v16：把 DPoP 接进请求

`HttpTask` 在构造请求时直接调用 App 自己的 provider：

```smali
DpopAuthSchemeProvider.INSTANCE.a()                    // 取 Provider（未登录为 null）
  .buildAuthorizationAndDpopHeader("GET", url)         // → Map<name,value>
  → Request$Builder.headers(Headers.of(map))
```

未登录时 provider 为 null，自动跳过（已实测：10102 仍 200）。
登录后，该调用会自动补上 **Authorization + DPoP**，无需手工传 token。

## 5. 登录后的取数配方（等账号就绪即可跑）

```bash
# 1) 手机 App 里手工登录一次（账密 / Passkey 均可）

# 2) 确认已登录：读 euid
adb shell am broadcast -a com.coupang.probe.PCID -p com.coupang.mobile   # PCID
#   （euid 可从 coupang-app 头第 14 字段观察，或直接看 App "我的"页）

# 3) 用探针在 App 内发请求（自动带 token + DPoP + 签名）
adb shell am broadcast -a com.coupang.probe.HTTP -p com.coupang.mobile \
  --es u "https://cmapi.coupang.com/modular/v1/endpoints/2333/sdp/v2/platform/products/35671790?sid=<sid>" \
  --es v /products
adb logcat -d -s CPHTTP CPBODY
```

## 6. 待验证（拿到账号后按顺序做）

| # | 实验 | 预期 |
|---|---|---|
| 1 | 登录后打 2333 PDP | 若 200 → 登录是主门槛；若仍 403 → 叠 KR 住宅 IP |
| 2 | 登录 + KR 住宅 IP 打 2333 | 预期 200（最可能的正解） |
| 3 | 登录后打 `/v3/cart/quantity`、心愿单 | 应返回 `RET0000`（当前是 `RET9999 Invalid request.`） |
| 4 | 观察 `RET4003` 是否出现 | 用来精确标注哪些端点需要登录 |
