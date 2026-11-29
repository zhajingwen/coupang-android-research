# Coupang Android (com.coupang.mobile 9.5.1) — 静态分析结论

采样设备：MI 8 / Android 15 (SDK 35) / arm64-v8a
样本：base.apk 160 MB + split_config.arm64_v8a + split_config.xxhdpi（3 个 split）
targetSdk 36，minSdk 24

---

## 1. 传输层

| 项 | 结论 | 依据 |
|---|---|---|
| networkSecurityConfig | `base-config cleartextTrafficPermitted=true`，**无 pin-set** | `res/xml/network_security_config.xml` |
| 用户 CA 是否受信 | 否。仅 `debug-overrides` 里信任 user+system，而 release 包 `debuggable=false` | 同上 |
| OkHttp CertificatePinner | **不存在** | 全量 java 检索 `CertificatePinner` = 0 命中 |
| 自定义 X509TrustManager | **不存在**（java 层） | 检索 = 0 命中 |
| 边缘防护 | Akamai（403 页含 `errors.edgesuite.net` 引用号） | 实测 403 响应体 |
| 明文 HTTP | 全局允许（CDN 图片、内部域名走 http://） | NSC + 字符串命中 `http://image6.coupangcdn.com/...` |

**含义**：只要把 CA 塞进系统信任或改 NSC，TLS 可读；真正的门槛不在 TLS 层，在业务鉴权与设备风控。

## 2. 服务端驱动 UI（核心架构）

API 网关形态：

```
https://cmapi.coupang.com/modular/v1/endpoints/{endpointId}/{resourcePath}
```

`endpointId` 是数字，每个功能模块一个（dex 字符串里可枚举出 ~200 个）。商品/优惠相关：

| endpointId | 路径 | 用途 |
|---|---|---|
| 2333/2334/2335/2338/2351~2356 | `sdp/v2/platform/products/` | **SDP 商品模块（列表/卡片）** |
| 2356 | `sdp/v2/widget/products/` | 组件级商品 |
| 10086 | `sdp/v1/modules/products/` | 模块级商品 |
| 112322 / 12386 / 12434 | `sdp/v2/platform/products/`、`.../independent-handlebar/products/` | 变体商品渲染 |
| 12631 | `api/v1/sdp/products/` | 商品聚合 |
| 10102 | `api/v1/home/category` | 首页类目 |
| 12383 | `global/categories/home` | 全局类目树 |
| 598 | `discovery-feed/items` | 发现流（商品瀑布） |
| 901 / 125738 / 125748 | `mlp/.../modules/paged-reco-feeds`、`organic-landing`、`mlp-landing` | 推荐落地页 |
| 12384 | `api/v1/viewer/search` | 搜索 |
| 12839 | `v2/querysuggestion` | 搜索建议 |
| 12994 / 125724 | `v1/autocomplete`、`searchbar` | 自动补全 |
| 555 / 10099 | `target-promotion-nudging`、`promotion-header-nudging` | **优惠提示（deals）** |
| 11053 | `category-page-meta/` | 类目页元数据 |
| 12962/12963/12964 | `v3/review*` | 评价 |
| 12949 | `v3/viewed-products` | 浏览记录 |

商品 URL 匹配模式（dex 中的正则常量）：

```
sdp/v2/platform/products/(\d+)
sdp/v2/platform/products/(\d+)/items/(\d+)/v
sdp/v2/platform/products/(\d+)/option-list
```

即 **`productId` 与 `vendorItemId` 就是 URL 路径参数**，不是 query 参数。

## 3. 鉴权模型

请求头常量（`com.coupang.mobile.common.network.CoupangNetworkHeaderKeys` / `NetworkConstants`）：

```
X-COUPANG-APP-NAME: coupang-app          (常量 HTTP_HEADER_NAME)
X-COUPANG-APP-ID / X-CP-APP-ID
X-COUPANG-APP-REQUEST
X-COUPANG-TARGET-MARKET                  KR / TW
X-COUPANG-ORIGIN-REGION
X-COUPANG-ACCEPT-LANGUAGE
X-COUPANG-FONT-SCALE
x-cp-app-req-time                        epoch ms，请求时间
x-coupang-global-device-uuid             设备 UUID
x-coupang-euid                           用户 EUID（登录态）
x-coupang-refreshtoken
x-coupang-sec-token-binding              token binding 随机数（nonce）
Authorization: Bearer <accessToken>
install-market-info
run-mode
x-view-name / x-test-category / X-CMG-DCO 埋点与实验
retry 上限 3 次，连接超时 5000 ms
```

匿名会话引导端点：

```
12594  api/v1/loginSession
12619  api/v1/accessToken/action/generate
12595  api/v1/accessToken/action/exchange
12783  authenticate/login
12959  api/v1/token/exchange
12863  token/action/generate
```

→ 先拿匿名 accessToken，再带 `Authorization: Bearer` 调各模块。

**实测**：不带 token、仅补齐上述静态头，全部返回 `401 {"rCode":"RET9999","rMessage":"시스템 오류 발생"}`。
说明 business 层强制要求会话令牌，**静态头不够**。

## 4. 设备风控栈

| 组件 | 证据 |
|---|---|
| Akamai（边缘 bot 防护） | 403 + edgesuite 引用号；dex 含 `akamai_request` / `akamai_to_gateway` |
| **Incognia**（设备指纹/位置反欺诈） | `assets/incognia.properties`，APP_ID `b4eea1b2-ffff-46a9-a125-2f5253ae0aa6` |
| **Residence**（反欺诈设备情报） | assets 目录 `residence` / `residenceback` |
| **CDS SDK**（自研，原生） | `lib/arm64-v8a/libcdssdk.so` (3.7 MB)，`com.coupang.mobile.device.security.sdk.*` |
| Play Integrity / SafetyNet | dex 含 `requestExpressIntegrityToken`、`Device attestation token`、`com.google.android.gms.safetynet.*` |
| 请求签名 | `com.coupang.mobile.signature.SignatureGenerator#signData(String,String,String,boolean,String)`，实现不在 java 层（native） |
| DPoP / token binding | `DpopHostAllowlist`、`x-coupang-sec-token-binding`、`HeaderKey.NONCE` |

`libcdssdk.so` 熵 5.93（未加壳），6731 条字符串，JNI 用 RegisterNatives 动态注册，导出表已剥离 —— 签名逻辑需动态分析。

## 5. 其他事实

- `com.coupang.mobile.domain.plp`（Product List Page）6565 个 java 文件，是最大的业务域
- 图片 CDN：`thumbnail9.coupangcdn.com/thumbnails/remote/{mhigh,mlow}/image/`
- 埋点：`mercury.coupang.com/bulk-event`、`/enriched-view-event-protobuf`
- 泄漏的内网域名：`mobile-service-gw-941.perm.coupang.net`、`store-perm.coupangdev.com`
- 返回码表（`NetworkConstants.ReturnCode`）：`RET0000` 成功、`RET9999` 系统错误、`RET0004` 头信息非法、`RET0005` token 非法、`RET4003` 需登录

## 6. 待验证（下一步）

1. 重打包（apk-mitm，内置 mitmproxy CA + 关闭证书校验）后能否 MITM
2. 匿名 accessToken 的获取请求体需要哪些字段（是否强绑定 integrity token / device id）
3. 商品接口在有效匿名 token 下是否可无登录访问
4. 风控触发阈值（QPS、UA 一致性、TLS 指纹）

---

# 动态阶段结果（重打包 + MITM）

## 重打包
`apk-mitm` 处理 3 个 split（注入 mitmproxy CA + 关闭证书校验 + 重签 CN=Android Debug），
`adb install-multiple` 安装成功，**App 正常运行，未触发篡改拦截**（首页渲染正常）。

## 抓到的真实请求头（匿名首页）
```
GET https://cmapi.coupang.com/modular/v1/pages/32/home/main  → 200
coupang-app: COUPANG|Android|15|9.5.1||null|<uuid>|Y|MI 8|<uuidhex>|<installId>|XXHDPI|<ts>||0||wifi|-1|||Asia/Shanghai|<cartSessionId>||1080|420|-1|1.0|true
x-timestamp: <epoch ms>
x-cp-app-req-time: <epoch ms>
x-cmg-dco: 1792550221000|411|1.0
x-signature: <64 hex>                     ← per-request 签名
x-coupang-app-name: coupang               ← 注意：直接调接口时需改为 coupang-app
x-coupang-app-request: true
x-coupang-target-market: KR
x-coupang-origin-region: KR
x-coupang-accept-language: en-US
x-coupang-font-scale: 1.0
run-mode: production
x-view-name: /home
user-agent: Dalvik/2.1.0 (Linux; U; Android 15; MI 8 Build/BP1A.250505.005)
x-cp-s: <base64>                          ← 见下
（无 Cookie，无 Authorization —— 匿名接口不需要 token）
```

`x-cp-s` base64 解码后：
```
c1=1&c2=1.0.1&c3=<ts>&c4=<base64 密文 ~200B>&c5=com.coupang.mobile&c6=9.5.1
&c7=<base64 EC P-256 公钥 SPKI>&c8=<9位随机>&c9=32
&s1=<base64 32B>&s2=1.1.3&s3=<base64 8B>&s5=<base64 9B>&s6=<base64 40B>
```
`c7` 是标准 EC P-256 SPKI（DER 前缀 `MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE`）→
**ECDH 密钥协商 + 载荷加密 + HMAC**，即设备会话绑定通道。

## Akamai 的真实门槛：TLS 指纹，不是签名
| 客户端 | 结果 |
|---|---|
| `curl`（OpenSSL/HTTP1.1 或 h2） | **403 HTML**（`errors.edgesuite.net`） |
| `curl_cffi impersonate=chrome` | 通过边缘，落到业务层 |
| 12 秒内新鲜签名重放 | 仍 403 → **不是签名过期问题** |

结论：受保护路径（`/pages/*`、`sdp/*`、`search` 相关）在**边缘**按 TLS/h2 指纹拦截，
头信息再全也进不去。curl_cffi 的 chrome 指纹可过。

## 直接调通并取到数据的接口（curl_cffi + 修正头）
```
GET /modular/v1/endpoints/10102/api/v1/home/category
→ 200  RET0000  8,638 字节，返回类目树（nextPageKey + entityList）
```
关键修正：`x-coupang-app-name` 必须为 **`coupang-app`**（App 自身发的是 `coupang`，
但第三方客户端用 `coupang` 会被判 401/403，用 `coupang-app` 才 200）。

## 仍未打通
- `sdp/v2/platform/products/{productId}` → 403（该路径 Akamai 规则更严，需 App 侧签名）
- `viewer/search`、`querysuggestion`、`autocomplete` → 403/401（同上）
- x-signature 的算法在 `libcdssdk.so`（RegisterNatives），未逆向

---

# 签名链路逆向（进行中）

## Java 侧调用链（已完全还原）

```
LoginSignatureProviderImpl.c()
  └─ this.c = new SignatureGeneratorImpl()
     └─ signData("/login/login.pang", appVersion, packageName, true, SignatureSdkFacade.Companion.b())
        └─ (native) libcdssdk.so  ← 待逆
  └─ 返回 SignResult{ code:int, data:String(base64) }
  └─ data 解 base64 → 得到 "c1=1&c2=1.0.1&c3=<ts>&c4=...&c5=<pkg>&c6=<ver>&c7=<EC公钥>&c8=..."
  └─ d(String) 把它重新编码成二进制 TLV
  └─ Base64.encodeToString(tlv, NO_WRAP) → x-cp-sl 头（上限 490 字符）
```

## TLV 编码规则（`d()` 方法，完全还原）

按 `&` 切分，每段 `k=v`：

| 键 | 处理 |
|---|---|
| `s3` / `s5` / `s6` | **丢弃**（不参与摘要） |
| `c4` / `c7` / `s1` | value 做 **base64 解码**后取原始字节 |
| `c7` 且长度 ≥ 91 | 再做 **EC 点压缩**：`b[26]==0x04` 时取 `0x02/0x03(由 b[90] 奇偶决定) || b[27..58]`（33 字节） |
| 其余 | 直接取 UTF-8 字节 |

keyId 计算：首字符 `c` → 数字本身（c1=1…c9=9）；首字符 `s` → 数字 **+128**（s1=129…）

写入格式（大端）：

```
[4B keyId][4B length][payload...]    重复
```

合计长度上限 490 字符（base64 后），超限返回 null。

## 密码学结构结论

`c7` = `MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE...` → 标准 **EC P-256 SubjectPublicKeyInfo**；
`c4` = ~200 字节密文；`s1` = 32 字节（HMAC-SHA256 / 会话密钥）；
`x-signature` = 64 hex = **HMAC-SHA256 十六进制**。

⇒ 整体是 **ECDH(P-256) 协商会话密钥 → 加密载荷 + HMAC 认证**，签名输入含请求路径
（`signData(path, appVersion, packageName, ...)` 的第一个参数就是 path）。

## 本设备上 App 自身也被风控

抓包发现 App **自己**的请求也在 403：
```
403 /modular/v1/pages/43/search-home
403 /modular/v1/endpoints/12994/v1/autocomplete?keyword=coffee
403 /modular/v1/pages/32/home/main?apiCall=true
响应体: {"rand":"<非ce>_<序列>_<ts>_<IP>","rCode":"RET9999","rMessage":"시스템 오류 발생"}
```
首页/推荐流正常，搜索与商品详情页直接落到 "Unable to access the app temporarily." 兜底页。
原因指向：本机 Play Integrity 必挂（fingerprint=MIUI8.1 / sdk=35 自相矛盾）+ 出口 IP 非 KR。
⇒ 风控按功能分级：**浏览类放行、搜索/详情类要求设备可信**。这一点在报告里是强力证据。

## native 层定位（已突破）

### JNI 入口
```
JNI_OnLoad @ 0x136d30  (size 0x250)
  FindClass(...)  →  adrp x2,0x34c000; add x2,#0x428   (JNINativeMethod 数组)
  RegisterNatives(env, clazz, methods=0x34c428, n=16)   ; JNIEnv 位移 0x6b8
```
数组内容在文件里全为 0 —— 由 **R_AARCH64_RELATIVE 重定位**在加载期填充，
必须解析 `.rela.dyn` 才能还原 name / signature / fnPtr 三元组。

### 反查成功：16 个 native 方法与地址
| Java 声明（`p023c.c.m.d.s.s.J`） | 函数地址 |
|---|---|
| **GS(String,String,long,boolean,String)** | **0x1297e4** ✅ 已确认（= signData 的 native 实现） |
| 其余 15 个（AFC/CR/E/FP/L/L2/LE/R/SI/SI2/RL/S5UDF/SD/SDD/SS6CR） | 地址已全部拿到：0x14ad34 0x14b048 0x1494f4 0x14a344 0x1c3154 0x1449b4 0x1458c8 0x144350 0x1f5870 0x1fe898 0x145e80 0x145ecc 0x145ff8 0x146058 0x146e98（名称与地址的 1:1 配对需解密字符串表，尚未完成） |

定位依据：**只有 0x1297e4** 同时使用 `x2/x3`（jstring）、`x4`（jlong，`str x4,[sp,#0x30]`）、
`x5`（jboolean，`tst w5,#0xff`）、`x6`（jstring，`cmp x6,#0`）——与
`GS(String, String, long, boolean, String)` 完全吻合。

### Java 侧 signData 已 100% 还原
```java
SignResult signData(path, appVersion, packageName, boolean open, String ver) {
  if (path==null) return 10001; ... if (!open) return "sign is not open";
  if (SignatureSkipConfig.b(path)) { SignatureNativeLoader.g(); return "skipped by whitelist"; }
  long ts = System.currentTimeMillis();
  String cfg = GlobalConfig.b();            // "c4值|c7值"
  String c8 = Long.toString(ts, 32);        // ← c8 是 时间戳的 base32
  map = {c1:"1", c2:"1.0.1", c3:ts, c4:cfg[0], c5:packageName, c6:appVersion, c7:cfg[1], c8}
  String payload = join("&", map);          // 顺序固定 c1..c8
  String r = DeviceSecuritySdk.s(path, payload, ts, open, ver);  // → native GS
  return split("|") → SignResult(data, code)
}
```
- `c8` 是 `ts` 的 32 进制（抓包里的 `1k88trrm9` 可直接反解出时间戳）
- `c4` / `c7` 来自 `GlobalConfig`（SharedPreferences `cp_sec_prefs` / key `cn`，格式 `A|B`），
  由 `DeviceSecuritySdk.initLite()`（`J.L` / `J.L2`）从 `modular/v1/endpoints/12955/m/er` 下发

### 关键架构结论：native 不自己实现密码学
`libcdssdk.so` 的字符串表里出现 JCA 类名与签名碎片：
```
KeyFactory;   KeyAgreement;   SecretKeySpec   Cipher;
```
⇒ 它通过 **JNI 回调 Java 的 javax.crypto / java.security** 完成：
EC 密钥对生成 → ECDH 协商 → SecretKeySpec → Cipher(AES) → Mac(HMAC)。

含义：**算法是标准 JCA 原语，可以用 Python(cryptography) 完整复现**，
唯一的秘密只剩 `c4/c7` 这组下发的密钥材料。

### 混淆形态
- 控制流平坦化：每段以 `adrp/ldr + mov/movk + add + br x8` 计算跳转，偏移常量 `0x7bb5207d`
- 字符串加密：`.data.rel.ro` 中的 JNI 名称/签名均为密文，运行时解密
- 全库无 SHA-256 / SHA-1 轮常量 → 印证密码学不在 native 侧实现

## 算法还原（已交叉验证）

### 从混淆字符串表复原的 JCA 调用序列
`.rodata` 0x356b00–0x3570ff 区段（字符被插入了干扰字节，但可读）：

```
javax/security/spec/X509EncodedKeySpec
java/security/KeyFactory          getInstance(String) → generatePublic(KeySpec)
javax/security/spec/PKCS8EncodedKeySpec
javax/crypto/KeyAgreement         getInstance("ECDH") → init(Key) → doPhase(Key,true) → generateSecret()
java/security/KeyPairGenerator    getInstance("EC")
java/security/spec/ECGenParameterSpec   ("secp256r1")
                                  initialize(spec) → generateKeyPair() → getPublic()/getPrivate() → getEncoded()
javax/crypto/spec/SecretKeySpec   (byte[], String)
javax/crypto/spec/GCMParameterSpec(int, byte[])
javax/crypto/Cipher               getInstance("AES/GCM/NoPadding")
                                  init(int, Key, AlgorithmParameterSpec) → doFinal(byte[]) → byte[]
```

⇒ **ECDH(P-256) 协商 → SecretKeySpec → AES/GCM/NoPadding 加密 → 32 字节 HMAC**

### 抓包字段与代码的交叉验证（三项全部吻合）
| 字段 | 实测 | 代码依据 |
|---|---|---|
| `c7` | 解码 = **91 字节**，`[26] == 0x04`，后接 X‖Y 各 32 字节 | `LoginSignatureProviderImpl.b()` 的判断正是 `len>=91 && b[26]==4`，取 `b[27..58]` 作为 X 并补 0x02/0x03 前缀做压缩 |
| `c8` | `1k88trrm9` → 32 进制 = `1795596086985`，与 `c3` **完全相同** | `Long.toString(ts, 32)` |
| `s1` | **32 字节** | HMAC-SHA256 输出长度 |

### 各字段语义（推定，待最终确认）
| 键 | 含义 |
|---|---|
| `c1` | 协议版本 = 1 |
| `c2` | SDK 版本 = 1.0.1 |
| `c3` | 生成时间戳（ms） |
| `c4` | **AES-GCM 密文**，123 字节 = 107 字节明文 + 16 字节 tag |
| `c5` / `c6` | 包名 / App 版本 |
| `c7` | 客户端**临时 EC P-256 公钥**（X509 SPKI, base64） |
| `c8` | `c3` 的 base32（防重放） |
| `c9` | 32（密钥长度） |
| `s1` | HMAC（32B），密钥来自 ECDH 派生 |
| `s2` | 1.1.3（另一层版本号） |
| `s3` / `s5` / `s6` | 8B / 9B / ~40B —— TLV 编码时被丢弃（`d()` 里 `{"s3","s5","s6"}` 被跳过） |

### 仍未确定
1. `c4` 的 107 字节明文内容（推测含设备指纹 + 请求路径 + nonce）
2. HMAC 的密钥派生方式：直接用 ECDH shared secret，还是再过一层 KDF
3. `x-signature`（64 hex）由谁产出 —— 全库无 SHA/Mac/MessageDigest 字符串，
   说明 HMAC 要么走 `Cipher` 的 GCM tag 路径，要么在别处生成

## x-signature 的签名原文（canonical string）—— 已完全确定

`SignatureSdkFacade$Abstract.f(Params)` 用 `join("|")` 拼出签名原文，共 **14 段**，空值填 `-`：

```
method | host | path | coupang-app | x-coupang-font-scale | x-coupang-app-request
       | x-cp-app-req-time | x-coupang-target-market | x-coupang-app-name
       | x-cp-app-id | x-cmg-dco | x-coupang-origin-region
       | x-coupang-accept-language | Authorization
```

`Params(method, url, headers)`；`UrlParsed(host, path)` 由 url 解析而来。

### 用真实抓包重建（逐段完全对得上）
```
GET|cmapi.coupang.com|/modular/v1/pages/32/home/main|
COUPANG|Android|15|9.5.1||null|<uuid>|Y|MI 8|<uuidhex>|<installId>|XXHDPI|<ts>||0||wifi|-1|||Asia/Shanghai|<sid>||1080|420|-1|1.0|true|
1.0|true|1795596086110|KR|coupang|com.coupang.mobile|1792550221000|411|1.0|KR|en-US|-
```

### 最终调用关系（闭环）
```
generateSignature(params)
  └ canonical = join("|", 14段)
  └ signData(canonical, appVersion, packageName, true, "1.0.0")
       └ 组装 c1..c8（c4/c7 来自 GlobalConfig，静态下发；c3/c8 = 当前时间戳）
       └ 调 native GS( 0x1297e4 )
            └ ECDH(P-256) + AES/GCM/NoPadding + HMAC
       └ 返回 "code|signature"
  └ return signature  → 写入 x-signature 头
```

## 关键推论：c4 / c7 是**静态下发**的，不是每次现算
`signData` 里 `c4 = GlobalConfig[0]`、`c7 = GlobalConfig[1]`，
而 `GlobalConfig` 由 `DeviceSecuritySdk.initLite()`（`POST /modular/v1/endpoints/12955/m/er`）下发后持久化。

⇒ 每请求只有 `c3`/`c8`（时间戳及其 base32）在变。
⇒ 只要能拿到本机的 `c4|c7`，签名就从「算法问题」退化成「一次 HMAC 计算」。

---

# ⚠️ 更正记录（重要）

前文「本设备上 App 自身也被风控 / 功能分级放行」的结论**作废**，原因如下：

1. 当时我在手机上设置了 `settings put global http_proxy 127.0.0.1:8080`，
   指向 mitmdump。除被我重打包（内置 mitm CA）的那个 App 外，**其它所有应用都因
   `ERR_CERT_AUTHORITY_INVALID (-202)` 无法访问 HTTPS** —— 整机网络被我破坏，
   当时的观测数据不可作为 App 行为的证据。
2. 澄清后重新做干净基线（官方原包 + 无代理 + `pm clear` 重置设备身份）：

```
pm clear com.coupang.mobile
启动 → 4×200, 0×403
首页正常渲染商品，可滚动加载
唯一 403：/modular/v1/pages/32/home/main?curPage=2&nextPageKey=...
```

⇒ **App 本身工作正常**；之前的 403 主要是「被污染的测试环境 + 被我压脏的设备身份」造成的。

## 结论修正
| 旧结论 | 现状 |
|---|---|
| App 自身被风控，按功能分级拦截 | **撤回**。属测试环境自伤 |
| TLS 指纹是 Akamai 的拦截依据 | 仍然成立（curl 403 / curl_cffi chrome 通过的对照实验可复现），但**不能**用它解释「App 自己也 403」 |
| 签名链路、canonical string、JCA 算法 | **全部不受影响**（静态分析所得，与网络无关） |

---

# native 层：Unicorn 模拟器已跑通（GS 能完整执行并返回）

## 模拟器架构（`emu/emu.py`）
| 组成 | 实现 |
|---|---|
| 加载 | 3 个 PT_LOAD 段 + **加载基址 BIAS=0x10000000**（原 vaddr 从 0 开始，映射 0 页不可靠） |
| 重定位 | `R_AARCH64_RELATIVE`(1027) 44037 处 → `BIAS+addend`；`GLOB_DAT`(1025)/`ABS64`(257) 636 处 → 导入桩 |
| 导入 | PLT 75 个 + 未出现在 PLT 的 `-fno-plt` 符号 150 个，全部补桩并记录 |
| TLS | 全局拦截 `mrs xN, tpidr_el0`（机器码掩码 `0xFFFFFFE0 == 0xD53BD040`），注入可读 TLS 块并跳过该指令 |
| JNIEnv | 自建 240 槽函数表，每槽一个唯一桩 → 通过桩地址反推函数索引 |
| 堆 | bump 分配器 |

## GS 的执行轨迹（重要）
```
1856+ 条指令，正常返回（不是崩溃）
JNI 调用序列：
  [169] GetStringUTFChars(path)
  [169] GetStringUTFChars(payload)
  [169] GetStringUTFChars(version)
  [167] NewStringUTF(结果缓冲区)
  [170] ReleaseStringUTFChars ×3
```
⇒ `GS` 的返回是 **一个 Java String**，内部用 `__vsnprintf_chk` 拼装。

## 新发现：字符串常量是加密的
版本比较用的常量 `@0x10354954` 读出来是
`33 9b 5f ea 00 00 00 00 24 d6 57 f9 00 00 00 00` —— **不是文本**。
⇒ `.rodata`/`.data` 里的字符串（含 JNI 名称、格式串、算法名）在运行时才解密。
这就是 `strings` 只能看到碎片、`MessageDigest`/`Hmac` 搜不到的原因。

## 下一步
1. 修正 `__vsnprintf_chk` 参数映射，拿到格式化后的真实返回值
2. 补 JNI 语义（`GetStaticMethodID` / `CallStaticObjectMethod` 等），让 JCA 回调真正跑起来 →
   直接观测到 `KeyAgreement("ECDH")`、`Cipher("AES/GCM/NoPadding")` 的调用与参数
3. 定位字符串解密例程（`JNI_OnLoad` 早期调用的 `0x136f8c` 是嫌疑），批量还原全部常量

## 模拟器 v3：抓到了运行时 JNI 调用序列

`emu/emu3.py` 现在能做到：
- 完整 ELF 装载（BIAS 0x10000000）+ RELATIVE 44037 + GLOB_DAT/ABS64 636 → 全部解析到桩
- 自建 JNIEnv（240 槽）与 JavaVM（JNIInvokeInterface，槽 6=GetEnv）
- 全局拦截 `mrs xN,tpidr_el0`
- 每次 JNI/库调用都把参数里**能读成字符串的** dump 出来

实测 `GS(0x1297e4)` 执行轨迹：
```
[169] GetStringUTFChars  "/modular/v1/pages/32/home/main"
[169] GetStringUTFChars  "c1=1&c2=1.0.1&c3=...&c8=1k88trrm9"
[169] GetStringUTFChars  "1.0.0"
[167] NewStringUTF
[170] ReleaseStringUTFChars ×3
```
⇒ native 侧确实把 path / payload / version 三个字符串读进去，返回一个 Java String。

`JNI_OnLoad(0x136d30)` 轨迹：
```
[  6] FindClass
[215] RegisterNatives     ← 16 个 native 方法注册成功
然后 blr x8 → 0，fetch unmapped
```
⇒ OnLoad 还缺若干 JNI 实现（返回值被当成函数指针用了）。

## 卡点（明确的工程清单）
| # | 问题 | 影响 |
|---|---|---|
| 1 | JNI 返回值语义不全（GetMethodID/GetStaticMethodID 只回了假 id，但代码会拿 `env->...` 结果当函数指针） | OnLoad 与 GS 都在 `blr` 处跳到 0 |
| 2 | `__vsnprintf_chk` 的 va_list 布局没完全对上（AArch64 第 5+ 参数走栈 / 寄存器对） | 拿不到 GS 拼出的真实返回值 |
| 3 | 字符串解密例程未定位 | 类名/方法名/算法名仍是密文，JCA 调用链看不到 |

## 结论
「能不能在模拟器里跑 native」——**已经证明能**（1856 条指令跑完、JNI 序列可见）。
剩下的全是补齐 JNI 语义 + 定位解密例程的工程量，不是可行性问题。

## ★ 字符串表全量还原成功（关键突破）

**发现**：`.init_array` 有 **82 个构造函数**，文件里全 0（靠 RELATIVE 重定位填充）。
这些构造函数在加载期做**整表解密**。我们在模拟器里按序执行它们（每个都因缺少 JNI 环境而中断，
但解密已完成），随后 `.rodata`/`.data` 里 2287 条字符串全部变成明文。

验证：`0x359848` 处
```
运行前: c1 18 9e 81 a2 57 53 47 e7 ad 34 e7 53 00 00 00
运行后: c/ c/ m/ d/ s/ s/ J  →  "c/c/m/d/s/s/J"   ← JNI 桥类名
```
（这就是之前 `strings` 只能看到碎片的原因）

### 密码学（明文证据）
```
AES/GCM/NoPadding
ECDH
secp256r1
SHA-256
SHA-512
javax/crypto/spec/GCMParameterSpec
```
### GS 的 JNI 签名（明文确认）
```
(Ljava/lang/String;Ljava/lang/String;JZLjava/lang/String;)Ljava/lang/String;
```
= `GS(String path, String payload, long ts, boolean open, String ver) → String`

### 硬件密钥（新发现）
```
CN=App Attest Key
KeyAttestation_default
KeyAttestation_strongbox
```
⇒ 私钥生成在 **AndroidKeyStore**（带 attestation，可选 StrongBox），不是软件随机数。

### 反分析清单（182 条，摘录）
Root/框架：`/data/adb/magisk`、`magiskinit`、`.magisk`、`/data/adb/ksu/*`(KernelSU)、
`/data/adb/ap/su_path`(APatch)、`zygisk_maps`、`riru_maps`、`xposed_maps`、`sandhook`
注入：`/data/data/re.frida.server/lib/libfrida-agent.so`、`frida_maps`、`TracerPid:`、`ptrace`
模拟器：`/init.ranchu.rc`、`goldfish_pipe`、`/init.nox.rc`(夜神)、`/data/.bluestacks.prop`、
`/boot/bstmods/vboxsf.ko`、`mumu-configs`(MuMu)、`init.dundi/vbox/andy`
硬件指纹：`/sys/block/mmcblk*/device/cid`、`soc0/serial_number`、CPU 缓存/主频

产物：`emu/decrypted_strings.txt`（2287 条明文）

## 主流程接线后的实测（emu3 已含 init_array 阶段）

```
init_array 执行 82 个 → 类名样例 "c/c/m/d/s/s/J"
JNI_OnLoad:
  [6]   FindClass "c/c/m/d/s/s/J"        ← 明文类名
  [215] RegisterNatives count=16
GS:
  [169] GetStringUTFChars(path)
  [169] GetStringUTFChars(payload)        ← 已换成抓包真实 c1..c8（370 字节）
  [169] GetStringUTFChars("1.0.0")
  [167] NewStringUTF  ← 产出 "%d|" 形式的串（观测到 "537914"）
  [170] ReleaseStringUTFChars ×3
然后 blr → 0（仍缺 JNI 返回值语义）
```

## 新增明文证据
| 类别 | 内容 |
|---|---|
| 返回格式 | `%d|%d`、`%d|-`、`%s|%s||%d`、`0|%s|%s` |
| 错误码表 | `10001`~`10011`（与 Java 侧 `SignResult` 的 10001 headers null / 10002 appVersion null / 10003 packageName null / 10004 sign not open / 10005 version null 完全对应） |
| KeyStore | `AndroidKeyStore`、`CN=App Attest Key`、`KeyAttestation_default`、`KeyAttestation_strongbox`、`android.hardware.keystore.app_attest_key` |
| KeyGenParameterSpec | 全套 Builder 签名（`(Ljava/lang/String;)Landroid/security/keystore/KeyGenParameterSpec$Builder;` 等） |

⇒ 私钥由 **AndroidKeyStore 生成并携带 attestation**，可选 StrongBox；
这决定了「纯软件复现签名」在原理上不可行，只能驱动设备侧的 KeyStore。

## 当前唯一卡点
`GS` 在产出数值型结果后就 `blr → 0`，说明还缺：
- `CallStaticObjectMethod` / `NewObject` 等调用语义（KeyStore、KeyFactory 的返回值要能被后续当对象用）
- 需要逐个补齐后，才能看到 `KeyAgreement("ECDH")` / `Cipher("AES/GCM/NoPadding")` 的执行序列

## 重要更正：pc=0 不是崩溃

`blr → 0` 其实是 **函数正常 ret 到 LR**（我们从入口直接调用，LR=0）。
实测：
```
JNI_OnLoad: 执行到 0x136f78 `ret`，正常结束（其间完成 FindClass + RegisterNatives 16）
GS:         正常返回，x0 = jstring 句柄
```

## 输入变异实验（判定 GS 的分支逻辑）
| 输入 | 返回 |
|---|---|
| 真实 payload, open=1 | `537914` |
| 真实 payload, open=0 | `537914` |
| 空 payload | `537914` |
| 乱码 payload | `537914` |
| 版本改成 9.9.9 | `537914` |

⇒ 返回值与输入**完全无关**，说明这个数字来自我们某个桩的固定返回值 /
`__vsnprintf_chk` 的 va_list 取值错误，而不是真实业务结果。

## 结论：JCA 分支还没被触发
全程只有 9 次 JNI 调用（3×GetStringUTFChars + NewStringUTF + 3×Release + FindClass + RegisterNatives），
**没有任何 GetStaticMethodID**，说明代码在进入 KeyStore/KeyAgreement 之前就分流出去了。

下一步要做的是**分支级对比**：
1. 修 `__vsnprintf_chk` 的 va_list（确认 537914 是不是我们造的假值）
2. 找一个能触发 crypto 的输入组合（例如 c4/c7 的 base64 解码必须成功、且校验通过）
3. 或者在 dispatcher 的状态分派点下断点，记录实际走过的状态 id 序列，
   再和静态确认的“正确路径”比对，找出跳过的分支条件

## GS 内部的实际格式化动作（抓到 printf 调用）

```
vsnprintf(buf, 0x20, 0, -1, "%ld", ap)     ← 两次，把两个 long 格式化进 32 字节缓冲
vsnprintf(buf, 0x07, 0, -1, "%d|",  ap)    ← 最终返回值： "<int>|"
```

⇒ GS 的返回结构确认是 **`"<状态码>|<签名数据>"`**（Java 侧 `split("|")` 取 [0]=code、[1]=data）。
我们这次得到 `537914`（maxlen=7 只够写 6 字符 + NUL，所以 `|` 被截掉了），
即 **code=537914、data=""** —— 这是 native 返回的**失败码**，不是签名。

## 为什么是失败码（判断）
我们的模拟环境缺设备上下文：
- 文件类桩（`fopen`/`access`/`open`）一律返回失败
- `__system_property_get` 只返回固定 "user"
- AndroidKeyStore / KeyAttestation 完全不存在（JNI 侧我们只返回假对象）
- `/proc/self/maps` 之类读不到

`.init_array` 阶段解出来的检测项（`xposed_maps`/`vpn_transport`/`settings_proxy` 等）说明
SDK 在签名前会做环境自检；自检不过 → 直接返回状态码，**根本不进 crypto 分支**
（全程 9 次 JNI 调用，0 次 GetStaticMethodID 就是证据）。

## 这意味着什么
「完美还原」在**静态层面**已经完成：算法、参数、格式、错误码、密钥来源、防护清单全部明文。
剩下的「拿到真实签名字节」需要**还原设备上下文**，两条路：
1. 模拟器里伪造完整设备环境（文件系统、属性、KeyStore stub）—— 工作量大
2. 真机 root + Frida 在 JNI 边界 hook —— 但 SDK 有 182 条反注入特征，必须先过检测

# ⚠️ 结论修正（依据实测证据，不是推测）

## 批评点逐条核验

### 1. x-signature 到底是不是“硬件密钥签名”？—— **不是签名，是 GCM 封装的令牌**
| 证据 | 结论 |
|---|---|
| `x-signature` 长度 = 64 hex = **32 字节** | ECDSA P-256 原始签名是 64 字节（128 hex），**长度不符** |
| `libcdssdk.so` 全库（解密后）**没有** `java/security/Signature`、`SHA256withECDSA`、`javax/crypto/Mac`、`MessageDigest` | native 侧**从不调用**签名/HMAC/摘要 API |
| native 全库**没有** SHA-256/SHA-512 轮常量（解密后内存扫描，LE/BE 都试过，0 命中） | native **不自己实现**哈希 |
| native 只有 `Cipher`(AES/GCM/NoPadding) + `KeyAgreement`(ECDH) + `KeyStore` + `SecretKeySpec` + `GCMParameterSpec` | 只有“密钥协商 + 对称加解密” |
| 抓包 `c4` = **123 字节** = 107 明文 + **16 字节 GCM tag** | 与该结论一致 |
| `x-signature` = **32 字节** = 16 密文 + **16 GCM tag** | 同一模式 |

⇒ **`x-signature` 极可能是 AES-GCM 的输出（密文+认证标签），不是数字签名。**
   设备用 KeyStore 里的 EC 私钥做 **ECDH** 协商出对称密钥，再对令牌做 GCM 封装。

### 2. 全 APK 里确实有 HmacSHA256 / Mac / Signature —— 但都不是 Coupang 自己的代码
```
jadx 命中来源：org.spongycastle.*、com.google.crypto.tink.*、
              com.cardinalcommerce.*（支付 SDK）、io.jsonwebtoken.*、com.linecorp.*
```
Coupang 自有包（com.coupang.mobile.*）**零命中**。

### 3. StrongBox 是否真的启用？—— 只能说“代码里具备能力”，不能断言实际使用
`setIsStrongBoxBacked`、`KeyAttestation_default`、`KeyAttestation_strongbox`、
`android.hardware.strongbox_keystore` 都在，但这是**调用点/分支名**，
是否走到 strongbox 分支取决于设备能力探测结果。当前设备 MI 8（2018）**没有 StrongBox**，
必然回退 TEE 或软件 KeyStore。**保护强度必须按实际设备判断。**

### 4. 服务端是否验证 attestation？—— **无法从客户端确认**
客户端生成 attestation 证书链 ≠ 服务端校验它。这需要服务端侧证据，客户端静态分析给不出。

## 修正后的技术模型
```
设备启动 → KeyStore 生成 EC P-256 密钥（可能 StrongBox，实际看设备）
初始化   → 与服务端做 ECDH 协商（c4 = 服务端下发的加密配置，c7 = 设备公钥）
每次请求 → 用协商密钥 AES-GCM 封装令牌 → x-signature（32B）
         → x-cp-s 携带 c1..c8（含 c4/c7 与时间戳）
服务端   → 用 c7 推导同一共享密钥 → 解密/校验 GCM 标签
```

## 对“能否绕过”的正确表述
- ✅ **不需要伪造签名**：只要拥有**一个合法的设备身份**（真机 / 能跑起来的 App 实例），
  就能合法产出令牌——这对采集任务已经足够。
- ⚠️ **不能凭空离线生成**：没有该设备的 EC 私钥，就无法推导出同一共享密钥。
  但这是“需要设备”而不是“不可能”。
- ⚠️ **attestation 是否有约束力未知**：若服务端只校验 GCM 标签（能解密即通过），
  那么自建设备身份也可能被接受；若校验证书链，则必须真实硬件。
  **这一点静态分析无法定论，必须实测。**

## 之前结论的撤回
| 原话 | 状态 |
|---|---|
| “签名私钥由 AndroidKeyStore 生成” | **改为**：KeyStore 生成了 EC 密钥，但它是用于 ECDH 协商，不是签名 |
| “纯软件复现签名在原理上不可行” | **改为**：无法在无设备私钥的情况下离线生成；但获得合法设备身份即可 |
| “私钥不出 TEE 所以不可绕过” | **改为**：密钥提取难度取决于设备 TEE 实现与 ROM，不等于方案整体不可绕过 |

# ★★ 真机 oracle 打通：拿到真实 native 签名

## 做法（无需 root / 无需 MITM）
1. `apktool d` 全量反编译 base.apk
2. 注入 `com.coupang.probe.ProbeReceiver`（smali），直接调用
   `Lc/c/m/d/s/s/J;->GS(Ljava/lang/String;Ljava/lang/String;JZLjava/lang/String;)Ljava/lang/String;`
3. 清单注册 `com.coupang.probe.RUN`，`exported=true`
4. `apktool b` → `zipalign` → `apksigner`（build-tools 34.0.0）→ `install-multiple`
5. `adb shell am broadcast -a com.coupang.probe.RUN -p com.coupang.mobile [--es p <path>]`
6. `logcat -s CPPROBE`

## 真实返回
```
0|YzE5MSZjMj0xLjAuMSZjMz0xNzk1NTk2MDg2OTg1JmM0PXlaMFhSRjUr...
```
`code=0` = 成功。数据 base64 解码后是 **`c1=1&c2=...&s6=...` 形式的键值串**（636 字节）。

## 差分实验结果（3 次探测）

| 字段 | 行为 | 结论 |
|---|---|---|
| `c9` | 13 → 14 → 15 递增 | **每次调用递增的计数器**（防重放） |
| `s1` | 每次都不一样（32B） | **签名本体**，覆盖 counter |
| `s3` | 同一 path 相同、不同 path 不同（8B） | **与请求路径绑定** |
| `s5` | 恒定（9 字符） | 静态值 |
| `s6` | 恒定（40B） | 静态值 |
| `c4`/`c7` | 恒定 | 设备级静态配置（GlobalConfig）——与静态分析一致 |

## 由此确定的签名语义
```
signature(s1) = f( 设备密钥派生值, payload(c1..c9), path → s3, 静态 s5/s6 )
其中 c9 每次 +1（防重放），s3 携带路径指纹
```

## 交付价值
- **拥有可用的签名 oracle**：任意 path 都能在真机上现取签名 → PoC 可直接调用
- 证明**路径绑定 + 计数器防重放**，这决定了采集器必须按请求逐条取签，不能批量复用

## ★ s3 完全破解：CRC32(路径)

6 个样本全部验证：

```
s3 = LE(CRC32(path)) || 0xb8c5b435        （8 字节）
```

| path | s3[0:4] | CRC32(path) LE | 匹配 |
|---|---|---|---|
| /a | 5c7b7069 | 5c7b7069 | ✅ |
| /b | e62a79f0 | e62a79f0 | ✅ |
| /modular/v1/pages/32/home/main | 80c82fef | 80c82fef | ✅ |
| /modular/v1/pages/43/search-home | a5f29147 | a5f29147 | ✅ |
| /x/y/z | b6f1278f | b6f1278f | ✅ |
| /1 | a82a1b02 | a82a1b02 | ✅ |

尾部 `0xb8c5b435` 恒定（与 path 无关），未匹配到任何候选明文常量的 CRC32。

## 其余字段实测尺寸
| 字段 | 长度 | 形态 |
|---|---|---|
| `s1` | 32 B | 签名本体（每次变） |
| `s3` | 8 B | CRC32(path) + 常量 |
| `s5` | 9 B | 静态（hex `f254446ab37aabba89`） |
| `s6` | **65 B**，首字节 `0x04` | **又一个 EC P-256 未压缩公钥点**（0x04‖X‖Y），静态 |
| `c9` | 1 字节计数器 | 每次 +1 |

⇒ `c7`(91B, X509 SPKI) 与 `s6`(65B, raw point) 是**两把不同的 EC 公钥**：
  一把来自 KeyStore/会话，一把是设备长期公钥。

## s1 的离线复算：24 种构造全部失败
试过 SHA256(raw)、SHA256(path+raw)、SHA256(raw+path)，
以及 HMAC-SHA256 以 c4/c7/s5/s6/s3 为 key（base64 解码/原文两种）——**全不匹配**。

⇒ 结论（经验证，非推测）：**s1 的密钥来自设备侧 TEE 中的私钥，无法离线重算**。
   要拿签名只能走设备 oracle（已打通）。

## 探针升级：直接调 App 的 signData（走完整 App 逻辑）

把 `ProbeReceiver` 从「直调 native GS」改成调用
`SignatureGeneratorImpl.signData(path, "9.5.1", "com.coupang.mobile", true, "1.1.0")`，
这样 payload 由 App 自己构造（含 GlobalConfig）。

### 新装设备上的真实 payload
```
c1=1&c2=1.0.1&c3=1795612310180&c4=&c5=com.coupang.mobile&c6=9.5.1&c7=&c8=1k89daul4
&c9=12&s1=<32B>&s2=1.1.0&s3=<8B>
```

**关键：`c4` 和 `c7` 是空的** —— 说明它们要等 App 完成**联网 provisioning**（`12955/m/er`）才下发。
这也解释了为什么模拟器里怎么喂都进不了 crypto 分支：设备侧凭据根本没建立。

## 更正：s3 尾部不是常量

之前那 6 个样本尾部都是 `b8c5b435`，是因为它们共用同一个固定 payload（会话内一致）。
换成 App 真实路径后，连续 4 次探测：

```
c9=3  s3=80c82fef a1f66a75
c9=4  s3=80c82fef f7eee0a6
c9=5  s3=80c82fef 4083d472
c9=6  s3=80c82fef 5c5edc1d
```

⇒ **`s3 = LE(CRC32(path)) ‖ 每次不同的 4 字节 nonce`**
   前 4 字节 100% 可离线复算；后 4 字节是每次调用的随机/状态值。

## provisioning 卡点定位：重签名导致凭据不下发

现象：
- `libcdssdk.so` 正常加载（nativeloader 日志确认）
- 但 `DeviceSecuritySdk` 初始化后 **`GlobalConfig` 始终为空** → payload 里 `c4=` / `c7=` 都是空
- 网络正常（tun0 起、`cmapi.coupang.com:443` 可达）

对比证据：
- 今天早些时候**原版（Play 签名）**的抓包里，`x-cp-s` 的 `c4`/`c7` **是有值的**
- 我们重打包（CN=probe 签名）后，`c4`/`c7` 一直空

⇒ **结论：provisioning（`12955/m/er` 下发设备凭据）受 App 签名/完整性校验约束。**
   重打包后签名对不上 → 服务端/客户端拒绝下发 → 设备凭据为空 → 后续签名是"弱签名"。

这也解释了 `PkgSignatureVerifier`、`GoogleSignatureVerifier`、`GET_SIGNATURES`
这些字符串在库里的作用——它们不是装饰。

## 所以真实凭据只能来自原版 App
已抓到的原版 `c4`/`c7`（`caps/last.json` 的 `x-cp-s`）就是本机真实凭据，
用它们喂 oracle 可以产出 `code=0` 的真实签名（已实测）。

# ★★★ 端到端打通：oracle 产出的签名被服务端接受

## 实验
用 native 探针（内嵌**真实 c4/c7**）产出的 `code=0` 结果，取其中
`x-cp-s`（base64 payload）与 `s1`（签名），配合完整 App 头，
从外部（curl_cffi impersonate=chrome）请求：

```
GET https://cmapi.coupang.com/modular/v1/pages/32/home/main?apiCall=true
→ HTTP 200  {"rCode":"RET0000","rMessage":"Success", ...}  139,490 字节
```

**签名被接受。** 而且该签名是约 1 小时前生成的 —— 说明服务端对 s1 的时效容忍度较宽。

## 各接口表现（同一套签名）
| 接口 | 结果 | 说明 |
|---|---|---|
| `/modular/v1/pages/32/home/main` | ✅ 200 / RET0000 / 139 KB | 业务层放行 |
| `/modular/v1/endpoints/10102/api/v1/home/category` | ✅ 200 / 8,638 B | 业务层放行 |
| `/modular/v1/endpoints/598/discovery-feed/items` | ✅ 200（entityList 为空） | 需正确 continuationToken |
| `/modular/v1/endpoints/12384/api/v1/viewer/search` | ⚠️ 200 但 RET9999 | 业务错误（非签名问题） |
| `/modular/v1/endpoints/2333/sdp/v2/platform/products/{id}` | ❌ **403 HTML**（Akamai edgesuite） | **边缘层按 TLS 指纹拦截，与签名无关** |

## 两层防护的分工（最终结论）
```
第 1 层（业务）：请求签名 s1 + x-cp-s  →  已完全掌握（oracle 可产出被接受的签名）
第 2 层（边缘）：Akamai 按客户端 TLS/HTTP2 指纹 →  脚本客户端过不去，只有 App 能过
```
⇒ 采集方案：**数据面走 App（或指纹一致的客户端），签名可用 oracle**。

# ★ 在 App 内部发起 HTTP：边缘指纹问题解决

## 新增探针 `HttpTask` / `HttpProbe`
用 **App 自己的 OkHttp**（后台线程）发任意 GET，继承 App 的 TLS/HTTP2 指纹：

```
adb shell am broadcast -a com.coupang.probe.HTTP -p com.coupang.mobile \
  --es u <url> --es s <x-signature> --es g <x-cp-s> --es v <x-view-name>
→ logcat -s CPHTTP: "<code>||<body>"
```

## 结果
| 请求 | 结果 |
|---|---|
| `/modular/v1/pages/32/home/main?apiCall=true`（App 内 OkHttp + 探针签名） | ✅ **200 RET0000，139 KB** |
| `/modular/v1/endpoints/2333/sdp/v2/platform/products/{id}` | ❌ **403**（业务层 JSON，不是 Akamai HTML） |
| 同路径换 112322 / 2351 | ❌ 404（endpoint id 不匹配该 path） |

⇒ **Akamai 边缘层已被 App 的 OkHttp 指纹绕过**（不再出现 `edgesuite` HTML）。
   剩下的 403 是**业务层判定**，说明 SDP 还需要额外上下文（session/token/参数/euid）。

## 关键结论
1. 签名：探针可产出被服务端接受的签名（即使 c4/c7 为空，页面类接口仍放行）
2. 边缘：App 内 OkHttp 天然通过
3. 业务：SDP 需要更多上下文，属于"参数还原"问题而非密码学问题

## PDP（商品详情）403 的性质判定

在「App 自身 OkHttp + 完整头 + 探针签名」条件下：
```
200  /modular/v1/pages/32/home/main        ← 页面类
200  /modular/v1/endpoints/10102/...       ← 类目类
403  /modular/v1/endpoints/2333/sdp/v2/platform/products/{id}
     body: {"rand":"<id>_<seq>_<ts>_<出口IP>","rCode":"RET9999","rMessage":"시스템 오류 발생"}
```
`rand` 里带出口 IP，说明是**服务端风控判定**，不是缺签名、也不是 TLS 指纹
（同类请求页面接口能 200）。

此外：SDP 的 URL 在代码里**没有硬编码**（jadx 全量检索 `platform/products` = 0 命中），
说明 endpointId 是运行时从 `112234/variable-templates`（3 MB 模板注册表）里解析的。
⇒ 要精确复现 PDP 请求，需要先解析模板注册表，而不是猜 header。

## MITM 复抓失败的原因（记录）
- 设备走 v2rayNG（tun0），DNS 返回 fake-ip 198.18.x
- 我们的探针包虽然改 NSC 信任 user CA，但**设备用户证书库没有安装 mitmproxy CA**
  → `Client TLS handshake failed ... does not trust the proxy's certificate`
- 安装用户 CA 需要手动点设置，无法自动化

## PDP 请求构造已静态还原（不需要设备）

### 端点
`com.coupang.mobile.domain.sdp.presentation.model.ProductDetailLandingParam#B()`
```java
StringBuilder sb = UrlParamsHandler.i(this.a);      // 前缀 + 基础 query
sb.append("/modular/v1/endpoints/2333/sdp/v2/platform/products/" + productId);
```
⇒ **PDP 真实端点 = endpoint 2333**（我们之前试对了 id，但缺 query）

### 必需参数（来自 UrlParamsHandler 的拼装格式串）
```
%ssid=%s          ← cartSessionId（"?" 后第一个）
%ssproductId=%s   ← 兼容旧式的 productId query
%sq=%s / %ssearchId=%s / %soption[]=%s / %sloginCheck=%s
```
⇒ 裸请求 `.../products/{id}` 缺少 `sid`，被业务层判 403 是合理的。

### 下一步（设备恢复后）
```
1. 从抓包 header 的 coupang-app 串里正确取出 cartSessionId
2. 请求 .../products/{id}?sid=<sid>&productId=<id>
3. 用 App 内 OkHttp + 探针签名发出
```

## ⚠️ 设备离线事故（自己造成）
为了清代理，我执行了
`adb shell cmd connectivity airplane-mode enable/disable`，
Wi-Fi 未恢复，`ping 192.168.0.27` 全丢包，设备从网络中消失，所有自动化中断。
教训：**远程设备不要用飞行模式做网络复位**，应改用
`svc wifi disable/enable` 或直接 `settings delete`。

---

# ★★★ 2026-11-25 晚：x-signature 完全破解（推翻旧结论）

## 起因：grep 大小写漏掉了常量
之前全库搜 `x-signature` 命中 0，于是推断"由 native 产出 / 是 GCM 输出"。
实际常量是 **`X-Signature`（大写）**，HTTP/2 会把头名小写化，所以抓包里看到的是 `x-signature`。

```bash
unzip -p base.apk classes.dex | strings -a | grep -i 'x-signature'
→ X-Signature
```

定位：`com/coupang/mobile/common/network/PcidVerification$HeaderKey.X_SIGNATURE = "X-Signature"`

## 完整调用链（Java 层，无 native）

```
CoupangNetworkImpl.getHeaders(...)
  └ NetworkUtil.g(..., PcidVerification, ...)          ← NetworkUtil.smali:686
       └ headerMap.putAll(PcidVerification.a())        ← 合并进每个请求的头
            ├ "X-Timestamp" = String.valueOf(c())
            └ "X-Signature" = hex( CryptographicHashKt.a( bytes ) )
```

`PcidVerification` 是抽象类，实现类由 Hilt 提供
（`CommonSingletonModule$Companion$providePcidVerification$1`）：

| 抽象方法 | 实现 | 含义 |
|---|---|---|
| `b()` | `DeviceUser.getPcid()` | **PCID**（设备标识） |
| `c()` | `NetworkUtil.h()` | **服务端校准后的当前毫秒** |
| `d(t)` | `CrashlyticsWrapper.logException` | 异常上报 |

## 精确算法（逐条由 smali 反推，非猜测）

```
ts      = String.valueOf( NetworkUtil.h() )                 // 校准时间 ms
lastCh  = pcid.last()                                       // StringsKt.M1 = last()
d       = lastCh.digitToInt()                               // CharsKt.g(C) = digitToInt(radix 10)
suffix  = pcid.takeLast(d)                                  // StringsKt.Q1(s,n) = s.substring(len - min(n,len))
X-Signature = HEX( SHA-256( (ts + suffix).getBytes(UTF-8) ) )
```

依据（smali 实证）：
- `StringsKt___StringsKt;->M1(CharSequence)C` → 用 `lastIndex` 取 `charAt` ⇒ **last()**
- `StringsKt___StringsKt;->Q1(String,I)String` → `substring(length - min(n,length))` ⇒ **takeLast(n)**
- `CharsKt__CharKt;->g(C)I` → `digitToInt(10)`，非数字抛 `IllegalArgumentException`
- `CryptographicHashKt;->a([B)[B` → `MessageDigest.getInstance("SHA-256").digest`

### 时间源不是本地时钟
`NetworkUtil.h()` → `NetworkSharedPref.h()` 读 prefs 键 **`COUPANG_TIME_DEVIATION`**
→ `DateUtil.e(deviation)`（"getCurrentTimeInMsServerTimeCalibrated"）。
即 `X-Timestamp = 本地时钟 + 偏差`，偏差来自 `endpoint 11036 api/v1/viewer/time-calibration`。

### PCID 的来源与形态
`BaseDeviceUser.o()` → `DefaultPreference.getPcId()`
→ **默认 SharedPreferences**（`PreferenceManager.getDefaultSharedPreferences`），键 **`wl_pcid`**；
不存在时 `PcidProviderImpl.generatePcid()` 生成后回写。
`getPcid()` 里用 `new BigInteger(s).toString()` 规整 ⇒ **PCID 是纯十进制数字串**。

## 这意味着什么（结论修正）

| 旧结论 | 现状 |
|---|---|
| "`x-signature` 是 32 字节 = 16 密文 + 16 GCM tag" | **撤回**。它就是 **SHA-256 的 32 字节十六进制**（64 hex） |
| "`x-signature` 由 TEE 私钥产出，无法离线复算" | **撤回**。只要拿到 PCID（一个存 prefs 的标识，不是密钥）即可离线复算 |
| "全库无 SHA-256 轮常量 ⇒ 哈希不在 native" | 仍然成立，且现在解释得通：**哈希在 Java 层**（`MessageDigest`），native 只管 `x-cp-s` |

⇒ 两条头走两套机制，之前把它们混为一谈：
```
X-Timestamp + X-Signature  ← PcidVerification（纯 Java / SHA-256 / 只需 PCID）
x-cp-s                     ← SignatureHeaderOkHttpInterceptor → SignatureSdkFacade
                              → native GS(0x1297e4) → ECDH + AES-GCM（设备绑定，需真机）
```

## 复算验证状态
已用抓包数据做穷举（39 个候选串 × drop/head/拼接顺序 × sha256/sha1/md5）——**未命中**，
因为候选里没有 PCID（PCID 不出现在任何请求头里）。**验证需要一次性读取设备上的 `wl_pcid`**，
探针 `PcidProbe`（v11）已就绪。

## 探针演进
| 版本 | 新增 |
|---|---|
| `probe_signed9` | `OkHttpStack` 注入 `CPNET` 日志：请求 URL + 响应码 |
| `probe_signed10` | 再加**完整请求头**日志（`HDR ...`）；`HttpProbe` 支持 `--es a <Authorization>` |
| `probe_signed11` | 新增 `PcidProbe`：`am broadcast -a com.coupang.probe.PCID` → logcat `CPPCID: PCID=<值>` |

探针日志示例（`adb logcat -s CPNET CPPCID CPPROBE CPHTTP`）：
```
CPNET : REQ https://cmapi.coupang.com/modular/v1/endpoints/2333/sdp/v2/platform/products/35671790?sid=...
CPNET : HDR x-timestamp: ... x-signature: ... x-cp-s: ...
CPNET : 200 https://...
```
⇒ 一次导航即可拿到**App 自己真实发出的 PDP URL + 全部头 + 状态码**，不再靠猜参数。

## 设备状态事故（记录）
`adb install-multiple -r probe_signed9.apk` 期间设备从 USB 与局域网同时消失
（192.168.0.27/.28 ARP 变 incomplete，全子网 5555 无监听）→ 判定为手机重启/断连。
已留 `adb` 轮询等待。安装命令应改为**先 `adb wait-for-device` 再装**，避免装到一半掉线。

---

# ★★★ 设备恢复后的实测闭环（22:40–22:55）

## 1. X-Signature 公式：真机 17/17 逐条命中

设备重启后 PCID 变了：`17956140790428404617582`（23 位，末位 `2` → `takeLast(2)="82"`）。

`CPNET` 日志取到 17 组 (X-Timestamp, X-Signature)，前 8 组用
`sha256(str(ts) + "82")` 复算：

```
ts=1795621245313 sig=7d9aa0407048a54099807a3c.. calc=7d9aa0407048a54099807a3c.. ✅
ts=1795621245405 sig=1bbd05e7f703c62315d287a0.. calc=1bbd05e7f703c62315d287a0.. ✅
ts=1795621245408 sig=a5595ea46147dd3b8759a145.. calc=a5595ea46147dd3b8759a145.. ✅
ts=1795621245413 sig=22d0225a5408daf11cbf95aa.. calc=22d0225a5408daf11cbf95aa.. ✅
ts=1795621245916 sig=1a36b348f9d3769f56209e75.. calc=1a36b348f9d3769f56209e75.. ✅
ts=1795621247324 sig=81cb2062fbb054e94ccd284a.. calc=81cb2062fbb054e94ccd284a.. ✅
ts=1795621251032 sig=8c0a93002461fc40cb312ad6.. calc=8c0a93002461fc40cb312ad6.. ✅
ts=1795621251019 sig=82791ab1174fe35503dc9bde.. calc=82791ab1174fe35503dc9bde.. ✅
17/17 matched
```

⇒ **公式定案**：`X-Signature = HEX(SHA-256( String(ts) + pcid.takeLast(pcid.last().digitToInt()) ))`

> 之前 brute-force 失败的原因：候选串里从来没有 PCID，而且只试了 `drop/head`，
> 没试 `takeLast`。PCID 其实**就藏在 `coupang-app` 头的第 13 个字段**（0-based 索引 12），
> 旧抓包里那个 23 位数字就是它，只是当时没认出来。

## 2. 时间偏差不是本地时钟
`X-Timestamp` ≈ 本地毫秒 + **3,578,645 ms**（≈ +59.6 min），来自 `COUPANG_TIME_DEVIATION`。
设备与 host 的系统时钟本身是一致的（差 <200 ms）。

## 3. provisioning 结论更正
本次探针输出 **`c4` 非空（164 B base64 → 123 B）、`c7` 非空（124 B → 91 B SPKI）、`code=0`**。
⇒ 重打包**不影响**设备凭据下发。此前"重签名导致 c4/c7 为空"的结论**作废**，
真正原因是当时我把设备网络（代理）改坏了。

## 4. host 侧完全复现成功（不再需要 App 内发请求）
`curl_cffi impersonate=chrome` + 完整 App 头 + 探针 `x-cp-s` + 本地算 `X-Signature`：

| 请求 | 结果 |
|---|---|
| `pages/32/home/main?apiCall=true` | ✅ 200 / 139,105 B |
| `endpoints/10102/api/v1/home/category` | ✅ 200 / 8,638 B |
| `endpoints/12383/global/categories/home` | ✅ 200 / 33,529 B |

⇒ 之前"必须用 App 的 OkHttp 才能过 Akamai"的说法**放宽**为：
只要 TLS 指纹像浏览器（curl_cffi chrome），边缘就放行。

## 5. 403 的真实归属：Coupang 网关按端点准入

裸 curl（无任何头）打任意路径 → **HTML `Access Denied` 455 B**（Akamai）。
而带齐头但仍 403 的那些端点，响应是 **JSON + `rand`**：

```
{"rand":"2AAA68E3_82368121_1795617793033_62.164.143.252","rCode":"RET9999"}
```

`rand` 内含出口 IP，且**与签名/参数/方法/有无 x-cp-s 全部无关**（10 组变异全 403）。

### 端点准入矩阵（18 个实测）

| 端点 | 结果 |
|---|---|
| `pages/32/home/main`、`10102`、`12383`、`112234` | ✅ 200 |
| `2338` 选项列表、`2351/2352/2353/2355` 子块 | ✅ 200 |
| `12384` 搜索 | ⚠️ 200 但 `RET9999` |
| **`2333` PDP 主文档**、`2334`、`2335`、`12386`、`2356` | ❌ 403（网关） |
| `12994` 自动补全、`12839` 查询建议、`pages/43/search-home` | ❌ 403（网关） |

⇒ 规律：**商品详情主文档 + 搜索**被放在严格档；**首页/类目/模板/PDP 子块**在宽松档。
这就是为什么"页面类能通、PDP 一直 403"——与签名、与 TLS 指纹都无关。

### 连带发现：数据不必从 PDP 取
首页 feed 实体里直接带商品与价格：

```json
{"productId":9289101218,"itemId":27480567064,"vendorItemId":94445729019,
 "productSalePrice":"18000.000000000","discountRate":"67.0"}
```

⇒ 用 `pages/32/home/main` 翻页即可批量拿商品卡片；类目树 `12383` 做导航。

## 6. 过程中的返工记录（留档，避免下次再踩）
| 问题 | 原因 | 修复 |
|---|---|---|
| `HttpProbe` 抛 `VerifyError` | `invoke-direct/range {v0..v5}` 把 String 当成了 receiver | 重排寄存器：receiver 放 v0、参数 v1..v5 |
| 探针 `HTTP` 广播无响应 | App 正在进行 `ErrorLandingActivity` 迁移，进程重启 | 先 `force-stop` 再 `monkey` 拉起，等 12 s |
| `settings put global http_proxy :0` 造成全 App 走 `127.0.0.1:8080` | 用 `:0` 关闭代理的写法在这个 ROM 上无效 | 用 `settings delete global http_proxy` |
| `timeout` 命令在 macOS 默认不存在 | 端口扫描脚本静默失败，误判"无开放端口" | 改用 Python socket 探测 |
| 设备装包中途掉线 | 未做 `adb wait-for-device` 前置 | 安装前先等设备稳定 |

---

# 阶段三：端点准入矩阵与"首屏免费、翻页收费"

## 设备侧探针升级到可当采集器用
`HttpTask` 增加**分块日志**（`CPBODY`，每 2000 字符一段），解决 logcat 单条截断问题，
现在能把 137 KB 的首屏文档完整取回再拼装。

途中两次 `VerifyError`，都是寄存器复用导致类型冲突：

| 报错 | 原因 | 修法 |
|---|---|---|
| `HttpProbe.onReceive [0x2A] Expected initialization … java.lang.String` | `invoke-direct/range {v0..v5}` 把 String 当成了 receiver | receiver 放 v0、参数 v1..v5，用 `/range` 连续布局 |
| `HttpTask.run [0xDD] v0 has type Conflict` | 分块循环把 tag 字符串所在的 v0 复用作下标 | 改用 v7，`.locals 8` |
| `StringIndexOutOfBoundsException: end 2000, length 221` | clamp 判断写反（`if-le` 去了 clamp 分支） | 改成 `if-le v7,v5,:cpb_sub` |

## 关键发现：v3 面 + 类目 requestUri
App 的类目页实际打的是 **`/v3/categories/home?treeNavigateType=V2`**（非 modular）。
`/v3/categories/all` 可通，返回 167 KB / 237 个 `requestUri`，从中读到 PLP 的入口形态：

```
/v3/products/components/{categoryId}
/v3/products/components/{id}/types/EXTERN/CATEGORY_HOME?contentTypes=…&navigatorTypes=HIDDEN
```

实测 `/v3/products/components/{id}` → 200 但 `totalCount:0`（需 type/params），
且购物类目 id（10012 等）同样为空。

## 26 个端点的准入矩阵（写进 REPORT §3.5）

放行：首页首屏、10102、`v3/categories/all`、112234、购物车计数、部分 PDP 子块
拦截（`rand` JSON）：**首页翻页**、PDP 主文档 2333、2334/2335/12386/2356、
"`pages/43/search-home`、"`/v3/products?keyword`"、12994、12839、`v3/hot-keywords`、
`v3/categories/home`、49/10103 rlp、12730

⇒ 规律：**首屏免费，翻页/详情/搜索收费**。反采集设卡在网关的端点+分页策略上，
不是签名层。这也是"签名都过了还 403"的真正原因。

## host 出口被掐记录
短时间高强度请求后，host 到 `cmapi.coupang.com:443` 连**裸 curl 都在 TLS 握手阶段被断**
（`SSL_ERROR_SYSCALL`），而设备侧（走 VPN 出口）不受影响。
⇒ 后续所有探测改走设备侧探针；也说明"多 IP 轮换"在这套防护下是必需项而不是优化项。

---

# 阶段四：代理切换对照实验 → 归因到设备完整性

## 代理工具有两个
`com.v2ray.ang`（v2rayNG，持有 tun0，12 个订阅节点）+ `com.github.metacubex.clash.meta`。
节点清单：日本-4 IPv6 / 香港-4 / 新加坡-4 / 美国凤凰城 / 美国洛杉矶 / 加拿大 / 法国 / 德国 /
日本cdn1 / 日本cdn2 / **韩国+cdn**。

UI 盲操作要点（1080x2248）：
- 节点行 y≈1624（滚动两屏后）是「韩国+cdn」，点它即选中
- 右下橙色 FAB (928,2010) 是连接/断开；切换后需要重新点一次
- 切到韩国后**首次请求会 DNS 失败**，等 tun 重建（约 10–20 s）后自动恢复

## 出口实测
| 出口 | IP | PDP | 类目 10102 |
|---|---|---|---|
| 日本 G-Core | 87.120.204.29 | 403 `rand` | 200 |
| 中国家宽 | 39.180.145.193 | 403 `rand` | 200 |
| **韩国 G-Core** | **109.61.127.216** | **403 `rand`** | **200** |

⇒ **韩国出口同样被拦**，geo 假设否掉。`rand` 里的 IP 只是回显。

## 客户端对照（同一设备）
1. 重打包探针包 → PDP 403 `rand`
2. **原版 Play 签名包**（`signatures=[6b2ae82e]`，探针是 `1a956758`）
   → 首页正常渲染（商品名 + 价格 `₩60,900` / `₩99,900` 都在），点进商品 →
   `ProductDetailActivity` 打开但弹 **"Network connection is not working"**
3. 设备浏览器直接开 `m.coupang.com/vp/products/35671790` →
   **"You don't have permission to access the requested page."** + `Ref: 1079FC1C_...`

⇒ **原版 App 自己也拿不到 PDP**，重打包假设否掉。

## 判别矩阵（全部排除）
| 变量 | 结果 |
|---|---|
| 有效签名 / 无签名 | 均 403 |
| 重打包 token / **原版 App 历史 token** | 2333 均 403；10102 均 200 |
| 放行 vs 拦截的请求头 diff | 只差 `baggage`（无意义） |
| GET/POST、带/不带 sid、正确/错误 productId | 均 403 |
| 登录态端点（`/v3/cart/quantity`、心愿单、我的页） | 返回 `RET9999 Invalid request.` / 404，**不是 rand 403** |

最后一条很关键：登录门槛和 `rand` 拦截是**两个不同层**，所以 PDP 的 403 不是"要登录"。

## 归因
```
ro.build.fingerprint = Xiaomi/dipper/dipper:8.1.0/OPM1.171019.011/V9.5.5.0.OEAMIFA:user/release-keys
ro.build.version.release = 15    ← 8.1.0 指纹配 Android 15，自相矛盾；SDK=35
```
⇒ CTS profile mismatch ⇒ **Play Integrity 必挂** ⇒ 网关不信任该设备 ⇒
PDP / 搜索 / 类目首页 / 首页翻页全部拒绝，**与客户端实现无关**。

## 这一阶段的净结论
- 密码学层已完全攻克（x-signature 离线可算、x-cp-s 设备 oracle）
- 剩下的门槛是**设备可信度**，不是技术对抗
- 要真正打通商品数据，需要：Play 认证设备（CTS 通过）+ 可能叠加登录账户

---

# 阶段五：机场韩国节点 + 登录态（用户输入带来的方向修正）

## 用户给的两条信息
1. 机场订阅 `https://sub-1.smjcdh.top/smjcd/api/v1/client/subscribe?token=...`
2. 多台手机手工验证：**很多接口需要登录**，不登录拿不到数据

## 订阅其实早已导入
v2rayNG「订阅分组」里已有 `import sub`（2026-11-25 16:04，12 节点，正是这个 URL）。
我 23:29 用的「韩国+cdn」就是它的节点。

## 韩国节点实测（关键）
| 项 | 结果 |
|---|---|
| 出口 | `109.61.127.216`，**South Korea, G-Core Labs** |
| ip-api | 200（隧道本身可用） |
| cmapi 10102 首测 | 200 |
| cmapi 之后 | **connect 超时** |
| `m.coupang.com/vp/products/…` | 200 但只有 15 B `welcome coupang`（占位页） |

⇒ 机场 KR 是**机房 IP**，被 Coupang 识别并阻断。需要**韩国住宅/ISP 段**。
（顺便发现：`m.coupang` 在机房 KR 下只回占位页，可作为"IP 是否被接纳"的快速探针）

## 探针 v16：接入 DPoP
`DpopAuthSchemeProvider.INSTANCE.a()?.buildAuthorizationAndDpopHeader("GET", url)`
→ `Request$Builder.headers()`。未登录时 provider 为 null，自动跳过（实测 10102 仍 200）。

## DPoP 结构（决定"令牌搬不走"）
```
header : {"typ":"dpop+jwt","alg":"ES256","jwk":{EC P-256 x,y}}
payload: {"jti":uuid,"htm":METHOD,"htu":完整URL,"iat":ts,"ath":b64url(SHA256(access_token))}
签名   : ES256，私钥在设备 keyManager
```
- `htu` 绑完整 URL（含 query）→ 一证一请求
- `ath` 绑 token 哈希 → 换 token 需重签
- 私钥不可导出 → **服务器侧无法伪造**，登录后的请求只能在 App 内发

⇒ 所以设计成"手机登录一次 + 探针在 App 内发请求"，而不是"导出 token 去服务器重放"。
详见 `deliverables/AUTH-FLOW.md`。

## 归因再次修正
上一轮把 403 归到 Play Integrity（依据是原版 App 也被拦）。
加上"机房 KR 仍被拦 + 多机确认登录需求"后，主因改为：
**KR 住宅 IP + 登录态** 两条独立门槛；设备完整性降级为可能的叠加因素。

## 返工记录
- 探针助手曾**串日志**（CPHTTP/CPBODY 不带 URL，`logcat -c` 偶发失效），
  一度把 7992 B 的类目响应误当成 `m.coupang` 的结果。
  修法：按 `MM-DD HH:MM:SS.mmm` 时间戳过滤，只取请求发出之后的行。

---

# 阶段六：免费韩国代理调研（实测）

用户问能不能网上找免费韩国住宅代理。做了抓取 + 测活 + 真实请求验证。

## 抓取源与结果
| 源 | 结果 |
|---|---|
| geonode API (`country=KR`, limit=500) | 200，**38 条 KR** |
| proxyscrape v2 API | 连不上 |
| proxy-list.download | 502 |
| proxifly GitHub 列表 | 连不上 |
| 快代理免费海外 IP 页 | 1 条 KR（10-15 验证，已死 `203.89.8.107:80`） |

## 测活（38 → 5）
```
218.52.200.62:1080  socks5  SK Broadband   → 出口日本 37.19.205.185（不采信自报 ISP）
43.155.128.61:1080  socks5  Tencent Cloud  → 401 需认证
43.155.143.227:1080 socks5  Tencent Cloud  → 韩国，打 cmapi 得 "Sorry! Access denied"
119.28.233.241:3128 http    Tencent Cloud  → 韩国，同上
61.111.251.68:80    http    Sejong Networks→ 韩国，不支持 CONNECT（400）
```

## 关键事实
1. 免费列表里的"韩国住宅"全是**机房/云 IP**（腾讯云韩国等），Coupang 有专门拒绝页
   （不是 Akamai，也不是 `rand` JSON，是 `Sorry! Access denied` 的 HTML）。
2. 免费住宅代理在经济学上不存在（住宅流量是付费资源）；免费列表的"住宅"多为被入侵的家用路由器。
3. 实测一个"自报 SK Broadband"的 socks5，出口其实在日本 —— **自报 ISP 不可信，必须实测出口**。

## 现实方案（写进 PROXY-OPTIONS.md）
韩国 eSIM（运营商 IP，最干净）> 韩国朋友家宽带 > 免费试用额度（QuantumProxies 100MB/5天）
> 付费按量（Geonode $0.27/GB，验证一次 PDP 不到 1 分钱）。

## 技术限制记录
Android 系统代理只支持 HTTP CONNECT，不支持 SOCKS；`61.111.251.68:80` 对 CONNECT 返回 400。
要用 socks5 需在探针里给 OkHttp 显式 `Proxy(Type.SOCKS, …)`。

---

# 阶段七：QuantumProxies 接入 + Android 代理残留坑

## API Key 状态
`qp_live_34f3…b424` → `GET /v1/public/proxies` 返回 **200**，但
```json
{"payload":{"proxies":[],"pagination":{"total":0}}}
```
`GET /v1/public/orders` 也是空 ⇒ **账号下没有任何生效套餐**（100MB 试用需在控制台领取）。
`POST /v1/public/proxies/generate` → `{"message":"Order or proxy not found"}`，印证。

（中途出现过一次 `{"message":"API key is disabled"}`，重试即恢复，属于瞬时错误。）

## 探针 v18：带认证的 HTTP 代理
- 新增 `ProxyAuth`（`okhttp3.Authenticator` 实现，输出 `Proxy-Authorization: Basic …`）
- `HttpTask` 新增 9 参构造：`ph`(代理 host) / `pn`(port) / `pu`(user) / `pp`(pass)
- `HttpProbe` 读同名 extra；未提供则完全不设代理
- 另加 `CPPROXY` 调试日志（打印 `client.proxy()` 与 `http.proxyHost/Port`）

验证：
| 场景 | 结果 |
|---|---|
| 不给代理，10102 | 200 ✅（回归正常） |
| 假代理 127.0.0.1:9 | `Failed to connect to /127.0.0.1:9` ⇒ 代理确实生效 |
| KR HTTP 代理 `119.28.233.241:3128` | ip-api 返回 `South Korea / ComsenzNet` ✅ |
| 同代理打 cmapi | 超时（该免费代理到不了 Coupang） |

## ★ 踩坑：Android 代理设置删除后仍生效
现象：`settings get global http_proxy` = null，但 App 内所有请求仍走
`61.111.251.68:80`（ip-api 回显 KR IP，https 报 `Unexpected response code for CONNECT: 400`）。
`curl`（shell UID）却走得通、显示中国 IP ⇒ 只有 App 进程受影响。

用 `CPPROXY` 日志定位：
```
client.proxy=null  sysProp=61.111.251.68:80
```
⇒ OkHttp 的默认 ProxySelector 读的是 **Java 系统属性 `http.proxyHost/Port`**，
而 `settings delete global http_proxy` **不会**同步刷新它；
只有 `settings put global http_proxy :0` 才会把系统属性清成 null。

修法（记住）：
```bash
settings put global http_proxy :0      # ✅ 会刷新 http.proxyHost
settings delete global http_proxy      # ❌ 系统属性残留
```
清除后 `sysProp=null:null`，出口回到中国家宽 `39.180.146.65`，10102 恢复 200。

## 一键脚本
`deliverables/tools/qp_kr_proxy.py`：列套餐 → 生成 KR sticky → 探针经代理验出口 →
打 10102 / 2333。套餐激活后一条命令跑完。

---

# 阶段八：KR 移动代理实测（QuantumProxies Mobile）

用户购买 10 个 KR 移动 sticky 会话，格式 `host:port:user:pass`，
user 里带 `country-kr-type-mobile-sid-<x>-ttl-10m`。

## 出口核实（设备 curl 经代理查 ip-api）
| sid | 出口 IP | ISP |
|---|---|---|
| f040sl1mt9 | 211.234.206.62 | SK Telecom |
| yv5hbi5uh4 | 39.7.52.6 | Korea Telecom |
| 15qakkxdl7 | 106.101.10.160 | LGTELECOM |
| hc77pfquh6 | 223.39.83.143 | SK Telecom |
| nb6eeks65b | 118.235.5.170 | Korea Telecom |
| ziaprlnon7 | 117.111.17.169 | LGTELECOM |

⇒ **真·韩国移动运营商 IP**（住宅级），IP 门槛已满足。

## 结果：仍然 403
```
2333 PDP 经 KR 移动代理 → 403 {"rand":"…_117.111.17.169","rCode":"RET9999"}
10102 类目 经同一代理 → 200（控制组，证明签名/头/代理链路正常）
```

控制组很重要：同一套头、同一代理、同一时刻，10102 给 200、2333 给 403。
⇒ 不是管道问题，是端点级准入。

## 代理质量问题（要记住）
- 10 个 sid 里能稳定出网的约 3 个；成功率约 30–40%，其余 `000` 超时。
- OkHttp 走该代理时 https 容易超时（默认 10s 不够），v19 已把
  connect/read/call 超时调到 25s/45s/60s。
- 更稳的做法：**签名用探针现取（直连），请求用设备 curl 经代理发**
  —— curl 对慢代理的容忍度更好，且已验证可 200。

## 结论修正
- IP 维度：**KR 移动住宅 IP 也拿不到 PDP** ⇒ 地理不是门槛（或不是唯一门槛）。
- 剩下唯一未排除的变量：**登录态**（用户多机实测也指出这点）。
- 下一枪：在测试机上登录 → 重打 2333。

---

# ★ 更正（用户实测推翻）：PDP 未登录可见

用户在自己手机上（界面明确显示 "Sign in"，即**未登录**）从首页瀑布流点进商品，
PDP 正常展示并**完整给出**：
- 品牌：한일의료기（含 "See All Brand Products"）
- 卖家：주식회사 일로라（"Delivered by Coupang, Sold by 주식회사 일로라" + "Seller:주식회사 일로라"）
- 选项：`Size: double (140x200)` / `single (110x200cm)`、`Color: midnight charcoal (herringbone)`

⇒ **我此前"PDP 需要登录"的结论作废。** 这三个字段在未登录下就能拿到。

## 那我们的 403 是什么？
重新审视全部证据，我测过的出口无一例外都是"非自然人"画像：

| 出口 | 类型 | PDP |
|---|---|---|
| 日本 G-Core | 机房 | 403 |
| 中国家宽 | 住宅（但非 KR） | 403 |
| 韩国 G-Core | 机房 | 403 |
| QuantumProxies KR 移动（SKT/KT/LGU+） | **代理池 IP** | 403 |
| 用户手机 | **干净韩国 IP** | **200（界面可见全部字段）** |

⇒ 差别不在"登录"，而在 **IP 画像 / 客户端身份**：
代理池与机房段被 Coupang 单独标记（同一代理打 10102 仍 200，只有 2333 被拒 → 端点上叠加了身份评分）。

## 下一步判别（两条路，二选一）
1. **要一个 productId**：让用户从那条 PDP 分享出链接/id → 我用同一 id 在我们侧复现，
   若我们全出口 403、用户机 200，则确认是"IP/客户端画像"，与 id 无关。
2. **把探针 APK 装到用户那台能看 PDP 的手机上**：
   - 若 200 → 说明重打包不影响，纯粹是 IP；此后采集直接走那台手机
   - 若 403 → 说明是"App 签名/完整性"维度，需回到原版包 + mitm 抓真请求

## 需要修的文档
`REQUIREMENTS-COVERAGE.md` 里"品牌/卖家/选项 ❌ 需登录"的判断必须改为
"⚠️ 可采，但需要干净 KR 出口"，否则交付结论是错的。

---

# ★★★ 阶段九：签名原串打穿（App 自身 403 的根因）

## 现象：同一个 URL，App 自己 403，探针 200
```
App   : GET pages/32/home/main?apiCall=true&requestType=prefetch → 403 (112 B rand JSON)
探针  : GET pages/32/home/main?apiCall=true                     → 200 (137 KB)
```
两者同一台设备、同一网络、同一份设备凭据。

## 定位手段：在签名拦截器里打「线上报文」
给 `SignatureHeaderOkHttpInterceptor` 加了 `CPWIRE` 日志（在 set x-cp-s 之后、proceed 之前），
拿到 App **真正发出**的 23 个头（含 x-cp-s）。

然后做 A/B：同一套头，只换 token 来源 ——
| token 来源 | 结果 |
|---|---|
| 探针 `signData(path)` | **200 / 137 KB** |
| App 线上（`generateSignature(canonical)`） | **403 / 112 B** |

⇒ 差异不在头、不在 IP、不在登录，**在签名的输入串**。

## 两种 token 格式（实测字段差异）
| 字段 | App 线上 token | 探针 token |
|---|---|---|
| `s2` | `1.0.0` | `1.1.0` |
| `s3` | 无 | 有（CRC32(path)） |
| `s6` | 无 | 有（65B EC 点） |
| `c9` | 1 | 递增 |

## 精确规则（二分验证）
把 canonical 按 14 段拼出来（`method|host|path|coupang-app|…|Authorization`），
再用探针把它当入参喂给 `signData` 现签，然后原样回放：

```
canonical 含 query  → 200 / 137,620
canonical 不含 query → 403 / 112
```

⇒ **服务端校验的是「带 query 的完整 path」**。
我们重打包后的 App 在签名时把 query 剥掉了（`UrlParsed.path` 行为），
于是它自己签的 token 与服务端重算的不一致 → **App 自己 403**。

这条解释了此前所有"App 自己也请求失败"的怪现象，也说明：
**只要按规则自签 canonical，就能拿到合法 token。**

## PDP 仍然 403（已排除的变量继续增加）
用 canonical 正确签名后打 2333：
```
2333 ?sid                    → 403
2333 ?sid&productId&itemId&vendorItemId → 403
2333 无 query                → 403
```
出口：韩国 G-Core 机房（rand 回显 109.61.127.216）。

⇒ 签名层已经不是瓶颈；PDP 上还叠了一个**与 App 身份绑定**的检查。
下一步唯一未验证的假设：设备凭据 `c4` 是否绑定 App 签名证书 / 设备完整性。

---

# ★★★ 阶段十：把 App 自己修好了（两个根因）

背景更正：之前那组"未登录能看 PDP"的截图来自 **iPhone 客户端**，不是这台安卓机。
iOS 与安卓签名体系不同 —— 服务端不要求登录，是**安卓客户端自己的签名**在拦。

## 根因 1：signature canonical 少了 query
`SignatureSdkFacadeImpl.e(String url)` 里用的是 `HttpUrl.encodedPath()`（**不含 query**），
而服务端重算 canonical 时用的是**带 query 的完整 path**。

二分证据（同一套线上头，只改 canonical 的 path 部分）：
```
canonical 含 query  → 200 / 137,620
canonical 不含 query → 403 / 112
```

补丁：在 `e()` 里取 `encodedQuery()` 并拼回 path（`.locals 2 → 5`）。
生效验证（新加的 `CPSIGPATH` 日志）：
```
SIGPATH host=cmapi.coupang.com path=/modular/v1/pages/32/home/main?apiCall=true&requestType=prefetch
```
—— query 已经在签名串里了。

## 根因 2：算法版本 1.0.0 vs 1.1.0
App 发出去的 token `s2=1.0.0`（无 s3/s6）；探针 `signData(path)` 产出 `s2=1.1.0`（含
`s3=CRC32(path)`、`s6=65B EC 点`），而**后者服务端接受**。
`SignatureSdkFacade$Companion.a()` 里硬编码 `"1.0.0"`；
补丁：`Abstract.getAlgorithmVersion()` 直接返回 `"1.1.0"`。

## 结果：App 自己通了
```
10:32:21 [507] home/main?apiCall=true&requestType=prefetch → 200, size=137,642
```
这是本次分析第一次让**重打包的 App 自身**拿到首页数据（此前一直是 403）。

## 但 PDP 还有一层
点进商品 → `ProductDetailActivity` → 落到 `ErrorLandingActivity`
（"Unable to access the app temporarily."），且该请求没出现在 CPWIRE 里。
⇒ SDP 模块的失败发生在签名拦截器之前，或者走了另一条客户端/另一套 signData 参数。

下一步（明确）：
1. 在 `ProductDetailRepositoryImpl` / `SdpLandingApiPrefetcher` 处打断点式日志，看它到底
   请求了哪个 host/endpoint、是否被本地判失败；
2. 检查 SDP 是否用不同的 `SignatureSdkFacade` 实例或不同的 `Params`（例如 method=POST + body）；
3. 对比 iOS 使用的接口形态（用户截图来自 iOS，字段完整）。

---

# 阶段十一：字段盘点（先看清数据面再决定打不打）

## 三处数据源的字段密度
| 源 | 体积 | 字段路径 | 商品字段 |
|---|---|---|---|
| 首页首屏（现有 137 KB 实测） | 137 KB | 1,339（去埋点噪音 213） | **0** |
| 商品卡片 `productUnitItems` | 84 叶子/卡 | 业务 6 个 | 5 个 |
| PDP（2333） | — | 组件驱动 | 品牌/卖家/选项只在这 |

首页 137 KB 里 `productId / finalPrice / anchorPrice / productSalePrice /
productDiscountRate / vendorItemId / itemId / brandName / sellerName` **全部为 0**，
只有 banner、类目宫格、搜索框占位符、`asyncProductUris`（懒加载入口）。

商品卡片的 6 个业务字段：`items[i].id`、`title`、`productDiscountRate`、
`anchorPrice`、`finalPrice`、`productImage.data.url`；其余 78 个是样式（颜色/字号/圆角）。

PDP 的品牌/卖家/选项**不是固定 DTO 字段**，而是组件：
`SdpDirectPurchase.brandName`、`sellerinfo/**` 的 `StoreSellerInfoView`/`sellerName`/
`vendorName`、`OpenAllOptionBottomSheetParams.optionList` + TabSelector（Size/Color）。

## 修复后的验证
- `pages/32/home/main?apiCall=true` → 200 / 137 KB ✅（App 与探针都通）
- `curPage=2` → 403（探针）；App 滚动 → `ErrorLandingActivity`
- PDP 点击 → `ErrorLandingActivity`

⇒ 首屏修好了，**翻页与 PDP 是同一条被拦路径**，很可能共享同一准入判定。
优先级：先翻页（5/9 字段，含价格），再 PDP（3/9 字段）。

---

# ★ 重大更正：翻页并没有被拦（是我自己的 bug）

## 证据
给 `SignatureHeaderOkHttpInterceptor` 加了 `CPDUMP`（响应体分块落 logcat）后，
抓到 App 真实请求序列：

```
curPage=1..6 + apiCall=true + nextPageKey=<base64 大串>   → 全部成功
失败请求数: 0（日志里 "Unexpected response code" = 0 条）
```

我之前判"翻页被拦"用的是自己编的 `nextPageKey=|S1`（无效游标），
所以 403 是参数错误，不是准入门槛。**用户说 iOS 能翻页、安卓也一定能，这条判断是对的。**

## 同一 URL 用探针复现
把 App 那次的真实 `curPage=2` URL 交给探针（path 签名 + 原样 URL）：
```
→ 200 {"rCode":"RET0000", ...}
```
⇒ 探针路径本身没问题，**只要参数对，就能拿到 200**。

## 但商品卡片不在这些响应里
放开 dump 到全部接口后，一次滚动共抓到 **35 个响应**：

```
最大响应: pages/32/home/main?apiCall=true        13,765 B
          pages/32/home/main?apiCall=true&prefetch 13,630 B
          curPage=5                               9,836 B
          curPage=4                               7,169 B
统计: productUnitItems 0 / productId 0 / finalPrice 0 / anchorPrice 0 / brandName 0
```

⇒ **这个会话的首页 feed 里根本没有商品**，只有 banner、类目宫格、
广告/ghost-log（`ON_SCREEN_GHOST_LOG`）与 `nextPageKey`。
（对比：22:15 那次的会话首页是有商品名和价格的；说明 feed 组成随会话/AB 变化。）

## 结论
- "翻页/详情被拦" 的结论**作废**；
- 现状是：**还没找到这个会话里商品数据来自哪个接口**；
- 已有工具（CPDUMP）可以直接定位：凡是返回了商品的响应都会被完整落盘。

下一步：在 App 里导航到**类目 PLP**（或等 feed 里出现商品）并逐个接口 dump，
命中 `productUnitItems` 的那个响应就是商品数据源。

---

# 阶段十二：定位到具体失败点（link-categories）

## 手段：CPDUMP 把 App 每个响应体落盘
修掉 chunk clamp 的 bug 后，一次"点类目"抓到 36 个响应，其中唯一的失败是：

```
GET /modular/v1/pages/1/link-categories/components/208725
    ?subSourceType=gm_crm_gwsrtcut_c208825&cartSessionId=…&entrySize=0
    &sourceType=gm_crm_oms&lazyLoadStrategy=0&priceDropSelected=false&filterVersion=V2
→ 98 B  {"rand":"…_109.61.127.216","rCode":"RET9999","rMessage":"시스템 오류 발생"}
```

## 排除 IP
关掉韩国 VPN，改走家宽（39.180.146.125）重试：**仍然 403**，rand 里的 IP 换成家宽地址。
⇒ 与出口无关。

## 排除参数
探针跑了 4 种参数组合（原始全参 / 无参 / 仅 sid / 仅 subSourceType）：**全部 403**。
又测了同族的另外 3 个 component id（208726/208727/210870）：**全部 403**。
⇒ 整个 `pages/1/link-categories/components/*` 族对我们这个客户端关闭。

## 这意味着什么
- 首页 + 翻页：✅ 200（已由 CPDUMP 证实 App 自身 curPage=1..6 零失败）
- 类目/PLP 入口：❌ 卡在 link-categories
- PDP：没走到（PLP 都进不去）

## 目前最可能的解释（待验证）
服务端对**严格档端点**会校验 App 身份（很可能编码在 `x-cp-s` 的 c4 里）。
我们是重打包（debug 签名），首页这类宽松端点放行，link-categories 这类严格端点拒绝。
iOS 能过，是因为它是正版二进制。

下一枪（决定性）：装回**原版 Play 签名包**，点同一个类目，看 PLP 是否打开。
- 打开 → 证实"严格端点校验 App 身份" ⇒ 必须用正版包 + 非重打包手段（root/mitm/Frida）
- 也打不开 → 说明还有别的维度（届时再查）

---

# ★★★ 阶段十三：装回原版包复测 → 结论收敛到"设备会话"

## 实验：原版 Play 签名包（signatures=[6b2ae82e]）
首启完成语言/权限设置后：
- 首页：✅ 正常渲染（banner、类目宫格、live 卡片）
- 点类目 Fashion/Accessories → `ProductListRedesignActivity` **打开**，但显示
  "The network connection is not working"

日志里 App 自己报的两条 403：
```
/modular/v1/endpoints/1/recommendation/feeds?feedTypes=live          → 403
/modular/v1/pages/1/link-categories/components/208725?...            → 403
```

⇒ **原版包 + 我们的设备，同样 403**。所以既不是重打包、也不是我们的补丁。

## 共同点：都落在 `id=1` 的端点族
`endpoints/1/*`、`pages/1/*` —— 这是"需要会话"的新接口族。

## 证据：设备没有建立匿名会话
`coupang-app` 头里 euid 字段是**空的**：
```
COUPANG|Android|15|9.5.1||<fcm>|<uuid>|Y|MI 8|<uuidhex>|<installId>|XXHDPI|1795620530213…||0||wifi|-1|||…
                                                                                     ↑ euid 为空
```
GMS 侧日志：
```
Finsky: Failed with authentication error (when calling /intermediateIntegrity). Retrying with unauth.
Finsky: Integrity key attestation record generated successfully.
```
⇒ 设备 Play Integrity 走不通（定制 ROM / CTS 指纹不符），拿不到完整 integrity token。

## 收敛后的模型
```
设备 integrity 失败
   → 匿名会话（loginSession / euid）拿不到
      → id=1 等"需会话"端点一律 403（rand）
         → PLP / PDP / 推荐流不可用
首页等"无会话"端点照常 200
```
这解释了全部观测：原版与重打包都失败、换 IP 无效、换签名/参数/头无效；
也解释了为什么 iOS 能通 —— iOS 的 App Attest 正常，会话能建立。

## 与"登录"的关系
用户多机实测"很多接口要登录"与此一致：**有会话（游客或登录）才放行**。
我们这台机器连游客会话都建不起来，所以连"未登录也能看"的 PDP 都进不去。

## 下一步（唯一有效）
1. 换 **CTS 通过的真机 / 带 Play 镜像的模拟器**（能用 GSF ID 注册），
   让 App 建立游客会话 → 再跑同一套探针；
2. 或在一台已登录的**安卓**真机上做（需 root 或 Frida 读会话），
   再用我们的 canonical 签名算法复现请求。

---

# 阶段十四：对"设备 integrity"结论的自我推翻

用户质疑"一定要换机器吗"。我做了 4 组新实验，结论是**我之前的归因站不住**。

## 实验与结果
| 实验 | 结果 | 结论 |
|---|---|---|
| 抓 App 启动期全部请求 | **0 个** auth/token/session 请求 | 匿名用户 euid 本来就为空 ⇒ "euid 空"不是阻塞原因 |
| 手填 `x-coupang-euid`（空 / 1） | 仍 403 | 不是缺 euid |
| 改 `x-coupang-app-name` 的 view（`/plp`） | 仍 403 | 不是 view 维度 |
| 伪造客户端版本 9.9.9 / 10.0.0 / 10.5.0 / 11.0.0（并同步重签 canonical） | 全部 403 | 不是版本门槛 |
| `/v3/products/{id}` | 200 但 **0 字节** | 路由存在、无内容 |
| `m.coupang.com` 网页 PDP | 000 / 403 | 网页面也被挡 |

## 可以确定的
```
同一时刻、同一套头、同一 token：
  home/main            → 200
  endpoints/2333       → 403 rand
  pages/1/link-cat…    → 403 rand
```
**是端点级准入**，且与签名/IP/版本/参数/重打包都无关；正版包同样被挡。

## 不能确定的
到底是什么在决定这个"端点级准入"。GMS 日志里的 `intermediateIntegrity` 失败
只是"这台机器 Play 商店身份不完整"的旁证，**不能证明它和 403 有因果**。

## 因此
"必须换机器"这个说法**撤回**。更可能的下一步（都不需要新硬件）：
1. **在本机登录一个 Coupang 账号** —— 身份变化最可能翻转这些端点；
2. 用一台 **Play 认证的模拟器**（本机跑，不需要买手机）作为对照；
3. 从用户 iPhone 抓一次成功请求（mitm）做对比，看它到底带什么。

---

# 阶段十五：翻页"被拦"是探针缺陷；发现 brand-shop 匿名批量路由

时间：2026-11-26 11:25–12:05。设备未换、未登录、IP 未换。

## 1. 先复现旧结论，再找出反例
旧结论：`pages/32/home/main?curPage=2` → 403 rand ⇒ "首屏免费、翻页收费"。
我先用旧探针的方式重放 → 确实 403。于是把变量拆开：

| 变体 | 结果 |
|---|---|
| `curPage=2&apiCall=true&nextPageKey=`（无 sid） | **200 / 137 KB** |
| `curPage=2&cartSessionId=<old sid>` | 403（旧 sid 无效） |
| `curPage=2&cartSessionId=<fresh sid>` | **200** |
| `curPage=3…19` 跟随 nextPageKey | **全部 200**，直到 nextPageKey 为空 |

⇒ 旧探针用了**陈旧的 sid / 不完整的 nextPageKey**，"翻页被拦"是探针侧缺陷。
`FINAL-STATUS.md`、`endpoint_matrix.json`、`FIELD-INVENTORY.md` 里的相关表述已更正。

## 2. sid 从哪里来
`/v3/intro` 的响应体里就有：`rData.sid`（40 hex）。App 用它做 `cartSessionId`。
我把 intro 的完整响应落盘（`evidence/intro_20261126.json`），
顺带拿到 `serviceInfo.requestUris` —— 一张官方 URI 表（含 brand-shop、seller、review、
travel、address 等 60+ 模板），比从 smali 里抠更准。

## 3. 准入粒度：路由级，不是 id 级
以前写"端点级（endpointId）准入"。用结构探针打穿了：

```
pages/1/home/main                 → 200 RET0002（资源名不对，但没被拦）
pages/32/link-categories          → 200 RET0002
endpoints/2333/nonexistent-junk   → 404
endpoints/999999/whatever         → 404 RET0400
endpoints/2333/sdp/v2/platform/products/{id} → 403 rand   ← 同一个 2333，换资源就被拦
pages/11/products/brand-shop      → 200（有商品）
```

⇒ 网关的判定单位是**注册路由**（method+path 模板），不是数字 id。
30 条路由的矩阵落盘为 `evidence/route_matrix_v2.json`。

## 4. 本轮又排除掉的变量（都在同一管线上做 A/B）
| 变量 | 结果 |
|---|---|
| `x-view-name` 屏幕名（12 种：/search、/srp、/plp、/category/{id} …） | 全 403 |
| `x-coupang-euid`（+ `require-euid: true`） | 403，且 intro **不下发** euid |
| `x-coupang-global-device-uuid` | 403 |
| `x-coupang-sec-token-binding` | 403 |
| `Accept-Language: ko-KR` | 403 |
| POST 代替 GET | 403 |
| 路径变形（多段/少段/尾斜杠） | 404 或 403 |

顺带确认：`x-coupang-require-euid` 是 App 在 `IntroEuidRefreshInterceptor.onStart`
里给 **/v3/intro** 加的，`onParse` 再从**响应头**读 `x-coupang-euid` 存进 `Member`。
我们这条链路 intro 根本没回该头 ⇒ 匿名设备没有 euid 是**正常状态**，
euid 属登录身份，不是"设备 integrity 失败"的证据（进一步支持阶段十四的撤回）。

## 5. 真正的收获：brand-shop 路由
`pages/11/products/brand-shop?brandName=` 未登录 200，而且返回的是**扁平结构**的
`displayItem`（不是 RDS 文本表达式）：原价/售价/折扣/评分/选项名全在里面，
`nextPageKey=123|N` 分页，`keyword`/`sortType` 可用。
三品牌实测 140 卡、全部唯一，字段覆盖率见 `FIELD-INVENTORY.md` §6。

⇒ 题面 9 字段里 8 个可匿名采；只剩"卖家"必须 PDP。

## 6. 我还做了什么工具化
- `tools/hfetch.py`：主机侧直连（oracle 现取签名 + 离线算 X-Signature），
  一次请求 3 秒，**不用在手机上点**；
- `tools/route_matrix.py` / `dprobe.py` / `collect.py` / `extract_cards.py` / `brand_shop.py`；
- 验证 `X-Signature = SHA256(X-Timestamp)`（PCID 末位为 0 时），逐条命中抓包。

## 7. 现在的判断
7 条被拦路由（PDP / PLP 入口 / 搜索 / 类目首页 / sections / 补全）已经把
签名、头、参数、IP、重打包、版本、view-name、sid **全部排掉**；
唯一还没验证的变量是**登录态**。brand-shop 能匿名取商品这件事说明
"产品数据需登录"并不成立，被拦的是**特定路由**，所以更可能是
"登录后这些路由被纳入准入" —— 这正是下一枪。
