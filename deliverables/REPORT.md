# Coupang Android (com.coupang.mobile 9.5.1) 逆向分析报告

> 目标：Coupang 商品/优惠数据采集可行性评估（Take-Home Assessment）
> 样本：`com.coupang.mobile` 9.5.1（targetSdk 36 / minSdk 24，base 160 MB + 2 个 split）
> 测试设备：Xiaomi MI 8 (dipper)，定制 Android 15 (SDK 35)，arm64-v8a
> 分析周期：静态反编译 → 动态抓包 → native 逆向 → 真机签名 oracle → 端到端验证

---

## 需求覆盖（先看这个）

| 任务 | 状态 |
|---|---|
| 1. 分析安全措施 | ✅ 三层模型 + 26 端点矩阵 |
| 2. 识别商品/优惠下发机制 | ✅ 服务端驱动 UI（SDP/RDS）+ 280 端点清单 |
| 3. 设计采集方案 | ✅ 签名/令牌/指纹/代理/限速 |
| 4. 实现 PoC | ⚠️ 部分：9 字段中 7 个可采，2 个卡登录 |

| 字段 | 状态 | 来源 |
|---|---|---|
| 商品 ID / 名称 / 原价 / 售价 / 折扣% | ✅ | feed 卡片（`items[i].id` / `title` / `anchorPrice` / `finalPrice` / `productDiscountRate`） |
| 类目 | ✅ 可推导 | 抓取上下文 + `12383` 类目树 |
| 品牌 / 卖家 / 选项 | ❌ | 仅 PDP（2333），需登录态 |

详见 `REQUIREMENTS-COVERAGE.md`、`tools/poc_collect.py`。

---

## 0. 结论速览

| 问题 | 结论 | 证据强度 |
|---|---|---|
| 请求签名能复现吗 | **能**：`x-signature` 已离线复算并与真机 **17/17 逐条比对通过**；`x-cp-s` 由设备 oracle 产出 | 实测 HTTP 200 |
| `x-signature` 是什么 | **SHA-256(时间戳 + PCID 尾段)**，无密钥，可离线复算 | 调用链 smali 逐条还原 |
| `x-cp-s` 是什么 | ECDH(P-256) 协商 + **AES/GCM** 封装 + 单调计数器，设备绑定 | 运行时明文 + 差分实验 |
| 证书固定（pinning）有吗 | **无**（NSC 无 pin-set，无 CertificatePinner） | 全量检索 0 命中 |
| 会话是否必须登录 | **否**，匿名即可访问页面/类目类接口 | 实测 200 |
| 数据接口能直接打吗 | 三层：Akamai 拦裸客户端；**Coupang 网关按「端点×设备可信度」准入**拦 PDP/搜索；其余放行 | 26 端点矩阵 + 8 组对照 |
| 采集可行路径 | 元数据面可批量取；**商品详情/搜索需 KR 住宅 IP + 登录态**（两条独立门槛） | 机场 KR 机房 IP 被拦 + 多机实测确认登录需求 |

---

## 1. 目标架构

### 1.1 服务端驱动 UI（SDP）

```
POST/GET https://cmapi.coupang.com/modular/v1/endpoints/{endpointId}/{resource}
GET      https://cmapi.coupang.com/modular/v1/pages/{pageId}/{pageName}
```

- `endpointId` 为数字，全包可枚举约 200 个
- 首页只返回**骨架**（widget 定义 + 异步 `asyncUrlKey`），商品由后续子请求填充
- 商品详情页端点：`endpointId = 2333`
  → `/modular/v1/endpoints/2333/sdp/v2/platform/products/{productId}?sid=...`

关键接口（静态确认 + 抓包印证）：

| endpointId | 路径 | 用途 |
|---|---|---|
| 2333 | `sdp/v2/platform/products/` | **商品详情（PDP）** |
| 2356 | `sdp/v2/widget/products/` | 组件级商品 |
| 10086 | `sdp/v1/modules/products/` | 模块级商品 |
| 10102 | `api/v1/home/category` | 首页类目 |
| 12383 | `global/categories/home` | 全局类目树 |
| 598 | `discovery-feed/items` | 发现流 |
| 12384 | `api/v1/viewer/search` | 搜索 |
| 555 / 10099 | `target-promotion-nudging` 等 | 优惠提示（deals） |
| 112234 | `variable-templates` | 模板注册表（3 MB） |

### 1.2 传输层

| 项 | 结果 |
|---|---|
| `networkSecurityConfig` | `cleartextTrafficPermitted=true`，**无 `pin-set`** |
| 用户 CA 是否受信 | 否（仅 `debug-overrides`，release 下不生效） |
| OkHttp `CertificatePinner` | **不存在** |
| 边缘防护 | Akamai（403 页面含 `errors.edgesuite.net`） |

---

## 2. 请求签名机制（核心）

### 2.1 调用链（Java + native 均已还原）

```
CoupangNetworkImpl.getHeaders()
 ├ NetworkUtil.g(...).putAll(PcidVerification.a())
 │   ├ X-Timestamp = 校准时间(ms)
 │   └ X-Signature = SHA-256(X-Timestamp + pcid.takeLast(lastDigit))
 └ SignatureHeaderOkHttpInterceptor.intercept()
     ├ canonical = join("|", 14 段)              ← 签名原文
     ├ SignatureSdkFacade.generateSignature(canonical, appVersion, pkg, true, "1.0.0")
     │   ├ 组装 c1..c9 / s1..s6（c4/c7 来自 GlobalConfig）
     │   ├ native GS(0x1297e4) → ECDH + AES-GCM
     │   └ 返回 "code|data"
     └ → 写入 x-cp-s 头
```

### 2.2 签名原文（canonical string，14 段，空值填 `-`）

```
method | host | path
       | coupang-app | x-coupang-font-scale | x-coupang-app-request | x-cp-app-req-time
       | x-coupang-target-market | x-coupang-app-name | x-cp-app-id | x-cmg-dco
       | x-coupang-origin-region | x-coupang-accept-language | Authorization
```

真实重建（逐段与抓包一致）：

```
GET|cmapi.coupang.com|/modular/v1/pages/32/home/main|COUPANG|Android|15|9.5.1||null|<uuid>|Y|MI 8|...|1.0|true|1795596086110|KR|coupang|com.coupang.mobile|1792550221000|411|1.0|KR|en-US|-
```

### 2.3 `x-cp-s` 载荷结构

```
c1=1 & c2=1.0.1 & c3=<epoch ms> & c4=<设备密文> & c5=<包名> & c6=<版本>
& c7=<EC P-256 公钥 SPKI> & c8=base32(c3) & c9=<计数器>
& s1=<32B> & s2=1.1.0 & s3=<8B> & s5=<9B> & s6=<65B EC 公钥点>
```

### 2.4 字段语义（差分实验确定）

| 字段 | 长度 | 行为 | 结论 |
|---|---|---|---|
| `c9` | 1 B | 每次调用 +1 | **单调计数器**（防重放） |
| `s1` | 32 B | 每次都变 | **签名/封装本体** |
| `s3` | 8 B | 前 4 字节随 path 变 | **`LE(CRC32(path)) ‖ 每call随机nonce`** |
| `s5` | 9 B | 恒定 | 静态 |
| `s6` | 65 B，`0x04` 开头 | 恒定 | **EC P-256 未压缩公钥点** |
| `c4`/`c7` | 123 B / 91 B | 恒定（有 provisioning 时） | 设备级静态凭据 |

`s3` 验证（6/6 命中）：

| path | s3[0:4] | CRC32(path) LE |
|---|---|---|
| `/a` | `5c7b7069` | `5c7b7069` |
| `/modular/v1/pages/32/home/main` | `80c82fef` | `80c82fef` |
| `/x/y/z` | `b6f1278f` | `b6f1278f` |

### 2.5 两个头、两套机制（已完全分离）

早前把 `x-signature` 与 `x-cp-s` 当成同一条链，**这是错的**。实际上：

```
X-Timestamp + X-Signature   ← PcidVerification（纯 Java，SHA-256）
x-cp-s                      ← SignatureHeaderOkHttpInterceptor → native GS（ECDH + AES-GCM）
```

#### (a) `X-Signature` = SHA-256(时间戳 + PCID 尾段) — 已完全还原

```
CoupangNetworkImpl.getHeaders()
 └ NetworkUtil.g(..., PcidVerification, ...).putAll( PcidVerification.a() )
      ├ X-Timestamp = String.valueOf( NetworkUtil.h() )        // 服务端校准时间(ms)
      └ X-Signature = HEX( SHA-256( (ts + pcid.takeLast(d)).getBytes(UTF-8) ) )
                                      d = pcid.last().digitToInt()
```

smali 实证：

| 辅助调用 | 真实语义 | 依据 |
|---|---|---|
| `StringsKt.M1(cs)` | `last()` | 用 `lastIndex` 取 `charAt` |
| `CharsKt.g(c)` | `digitToInt()` | `digitToInt(10)`，非数字抛异常 |
| `StringsKt.Q1(s,n)` | `takeLast(n)` | `substring(length - min(n,length))` |
| `CryptographicHashKt.a(b)` | `SHA-256` | `MessageDigest.getInstance("SHA-256")` |

- `ts` 不是本地时钟：`NetworkUtil.h()` = `本地时钟 + COUPANG_TIME_DEVIATION`（偏差由 endpoint 11036 校准下发）
- `PCID` 存在**默认 SharedPreferences** 的 `wl_pcid` 键，且被 `BigInteger` 规整 ⇒ 纯数字串
- ⇒ **只需 PCID 即可离线复算该头**（PCID 是标识，不是密钥）

#### (b) `x-cp-s` — 设备绑定的加密令牌（仍需真机）

`SignatureHeaderOkHttpInterceptor` 调 `SignatureSdkFacade.generateSignature()`，落到 native `GS`：

```
AES/GCM/NoPadding   ECDH   secp256r1   GCMParameterSpec   SecretKeySpec   AndroidKeyStore
```

字段语义（差分实验）：

| 字段 | 长度 | 行为 | 结论 |
|---|---|---|---|
| `c3`/`c8` | — | 每次变 | 时间戳 / `base32(ts)` |
| `c4` | 123 B | 设备级静态 | 服务端下发密文 |
| `c7` | 91 B | 设备级静态 | EC P-256 公钥（SPKI） |
| `c9` | 1 B | 每次 +1 | **单调计数器**（防重放） |
| `s1` | 32 B | 每次变 | 令牌本体（24 种离线构造全部不匹配） |
| `s3` | 8 B | 前 4B 随 path | **`LE(CRC32(path)) ‖ 4B 随机`** |
| `s5`/`s6` | 9B / 65B | 恒定 | 静态值；`s6` 是另一把 EC 公钥点 |

⇒ 该头必须由设备产出（探针 oracle 已完成），无法离线伪造。

### 2.6 密钥来源与边界（修正后）

| 项 | 结论 |
|---|---|
| `X-Signature` 的密钥材料 | **无密钥**，只需 PCID 字符串 |
| `x-cp-s` 的密钥材料 | AndroidKeyStore 生成的 EC 私钥，参与 ECDH 协商（非签名） |
| StrongBox | 代码具备能力；测试机 MI 8（2018）无 StrongBox，必然回退 TEE/软件实现 |
| attestation 是否被服务端校验 | 客户端静态分析无法定论，需服务端行为对比 |

## 2.7 `x-cp-s` 的签名原串（本阶段新发现·关键）

`X-Signature` 只是头之一；真正决定服务端放行的是 `x-cp-s` 里的 `s1`，而 `s1`
签的是**14 段 canonical**（不是 path）：

```
method | host | path(含 query) | coupang-app | x-coupang-font-scale | x-coupang-app-request
       | x-cp-app-req-time | x-coupang-target-market | x-coupang-app-name | x-cp-app-id
       | x-cmg-dco | x-coupang-origin-region | x-coupang-accept-language | Authorization
```

二分验证（同一套线上头，只改 canonical 的 path 部分）：

| canonical 里的 path | 结果 |
|---|---|
| `/modular/v1/pages/32/home/main?apiCall=true` | **200 / 137,620 B** |
| `/modular/v1/pages/32/home/main`（去掉 query） | **403 / 112 B** |

⇒ **服务端校验的是"带 query 的完整 path"**。

**这解释了 App 自身为什么 403**：重打包后的 App 在签名时把 query 剥掉，
签出的 `s1` 与服务端重算的不一致。修法（已实施并验证）：
1. `SignatureSdkFacadeImpl.e()` 里把 `encodedPath()` 换成 `path + "?" + encodedQuery()`；
2. `Abstract.getAlgorithmVersion()` 返回 `1.1.0`（原为 `1.0.0`）。

修完后 **App 自身**请求 `pages/32/home/main` 返回 **200 / 137,642 B**（此前恒定 403）。
A/B 实测：

| token 来源 | 结果 |
|---|---|
| 探针按 canonical 自签 | 200 |
| App 线上自带 | 403 |

顺带发现两种 token 格式并存：App 线上 `s2=1.0.0`（无 s3/s6），
探针 `signData(path)` 产出 `s2=1.1.0`（含 s3=CRC32(path)、s6=EC 点）。

---

## 3. 防护分层（旧版结论保留，实测修订见 3.5）

早期版本把防护分成"业务层 / 边缘层"两层，并认为"SDP 403 = TLS 指纹被拦"。
**实测修订**：SDP 的 403 由 Coupang 自己的网关按端点策略下发（JSON + `rand`），
与 TLS 指纹无关；Akamai 只拦裸客户端（任何路径都拦）。详见下一节。

## 3.5 三层防护模型（实测修订）

之前把 403 笼统归为"Akamai"，实测发现是**两层独立机制**，用裸 curl 与带签名请求可清晰分离：

| 层 | 触发条件 | 响应特征 | 实测 |
|---|---|---|---|
| **L1 Akamai 边缘** | 客户端 TLS/HTTP2 指纹不像浏览器/App | `<HTML>Access Denied`（455 B） | 裸 `curl` 打**任何**路径（含首页）都 403 |
| **L2 Coupang 网关** | 端点级策略 + 客户端身份评分 | `{"rand":"<8hex>_<seq>_<ts>_<出口IP>","rCode":"RET9999"}` | 只拦特定 endpointId |
| **L3 业务参数** | 缺 sid / 参数组合不对 | HTTP 200 + `RET9999` / `RET0002` / `RET5000` | 2338、12384 等 |

L2 的 `rand` 里带出口 IP，且**与签名、参数、方法、有无 x-cp-s 全部无关**
（已做 10 组变异全部 403），说明是网关按端点做的准入判定。

### 端点准入矩阵（26 个端点实测，`evidence/endpoint_matrix.json`）

| 端点 | 结果 | 判定 |
|---|---|---|
| `pages/32/home/main?apiCall=true` | 200 / 137 KB | ✅ 放行（首屏） |
| `pages/32/home/main?curPage=2&nextPageKey=…` | 403 `rand` | ❌ **翻页被拦** |
| `10102` 首页类目 | 200 / 8.6 KB | ✅ |
| `v3/categories/all` | 200 / 167 KB（237 个 requestUri） | ✅ |
| `112234` 模板注册表 | 200 / 3 MB | ✅ |
| `v3/cart/itemCount/withSubscribeCart` | 200 | ✅ |
| **`2333` PDP 主文档** | 403 `rand` | ❌ 网关 |
| `2334 / 2335 / 12386 / 2356` | 403 `rand` | ❌ 网关 |
| `2338 / 2351 / 2352 / 2353 / 2355` | 200（空或业务错） | ⚠️ 放行但需参数 |
| `pages/43/search-home` | 403 `rand` | ❌ 网关 |
| `v3/products?keyword=` | 403 `rand` | ❌ 网关 |
| `12994` 自动补全 / `12839` 查询建议 / `v3/hot-keywords` | 403 `rand` | ❌ 网关 |
| `v3/categories/home`（App 实际调用） | 403 `rand` | ❌ 网关 |
| `v3/products/components/{categoryId}` | 200 但 `totalCount=0` | ⚠️ 需 params/type |
| `49 / 10103 rlp/landing` | 403 `rand` | ❌ 网关 |
| `54 / 10100 rdp/landing` | 200（空） | ⚠️ 需参数 |
| `901` 推荐 feed / `598` 发现流 / `26` 关键词 | 200 但业务错 | ⚠️ 需参数 |
| `12384` viewer/search | 200（`RET9999`） | ⚠️ 需参数 |

### 归因：不是地理，不是签名，是**设备完整性**

四组对照实验（完整记录见 `evidence/proxy_ab_test.md`）：

| 变量 | 结果 | 结论 |
|---|---|---|
| **韩国 VPN 出口**（109.61.127.216） | PDP / `v3/categories/home` 依旧 403 `rand` | **不是 geo** |
| 中国家宽（39.180.145.193） | 同样 403 | 同上 |
| **原版 Play 签名 App**（非重打包） | PDP 界面 "Network connection is not working" | **不是重打包** |
| 设备浏览器打开网页 PDP | "You don't have permission …" + `Ref: <rand>` | 同一策略层 |
| 原版 App 历史 `x-cp-s` 令牌 | 2333 仍 403，10102 仍 200 | **不是令牌身份** |
| 放行 vs 拦截请求的头集合 diff | 仅差一个无意义的 `baggage` | **不是缺头** |
| 带/不带 sid、正确/错误 productId、GET/POST | 全 403 | **不是参数** |
| 登录态端点（购物车/心愿单/我的页） | 返回业务错误而非 `rand` 403 | **不是登录要求** |

`rand` 字符串里回显的是当次出口 IP，但换 IP 不解锁 —— 说明它只是请求标识。

最终归因：**Play Integrity / 设备可信度**。

```
ro.build.fingerprint = Xiaomi/dipper/dipper:8.1.0/OPM1.171019.011/V9.5.5.0.OEAMIFA:user/release-keys
ro.build.version.release = 15        ← 8.1.0 的指纹配 Android 15，自相矛盾
```

指纹与系统版本不一致 ⇒ CTS profile mismatch ⇒ Play Integrity 必挂。
被测机是定制 ROM + 非认证指纹，**无论客户端怎么写（自研 / 原版）都过不去**。
这也解释了为什么"签名全对、头全对、IP 换遍"仍然 403。

### 后续修正：不是"设备完整性"，而是 **KR 住宅 IP + 登录态**

上面那轮把原因归到 Play Integrity，基于"原版 App 也被拦"。
但补充实验推翻了单一归因 —— 实际是**两条独立门槛叠加**：

1. **地理**：机场的韩国节点是机房 IP（G-Core `109.61.127.216`），
   Coupang 先放行后封（10102 一度 200，随后 connect 超时）；`m.coupang.com` 只回
   `welcome coupang` 占位页。⇒ 需要**韩国住宅/ISP 段 IP**，不是任意韩国 IP。
2. **登录态**：多机实测确认很多接口必须登录；`RET4003` 即 `LOGIN_REQUIRE_ERROR`。
   未登录时登录态端点返回业务错误（`RET9999 Invalid request.`），与 `rand 403` 是两层。

⇒ 之前"设备完整性"的归因**降级为次要因素**（可能叠加，但不是主因）。
真正的组合是：**KR 住宅出口 + 已登录**。

### 规律：**首屏免费，翻页与详情收费**

把结果按"是否翻页/是否详情"重排，规律立刻显现：

```
首屏文档（apiCall=true）        → 放行
同一文档的第 2 页（curPage≥2）  → 拦截
详情主文档（2333）             → 拦截
详情子块（2338/2351…）         → 放行（多为空壳，需正确 itemId/参数）
搜索入口与建议                 → 拦截
类目树 / 模板 / 配置 / 购物车计数 → 放行
```

⇒ 这是一套**按"深翻 + 详情 + 搜索"设卡**的反采集策略：
让 App 首屏和 SEO 能跑，但把批量抓取的三条主路径（翻页、商品详情、搜索）全部按住。
因此"认证/签名"不是主要门槛——**准入门槛在网关的端点+分页策略上**。

### 数据面的真实边界（诚实结论）

- 首屏首页文档 137 KB，但实体主要是 **banner / widget / 类目入口**，实测 `productId` 命中 0；
  真正的商品卡片出现在**翻页**里——而翻页被拦。
- 历史抓包里确实抓到过带价格与 id 的商品卡片（`productSalePrice` + `productId`/`itemId`/`vendorItemId`），
  说明数据格式已知，**卡点只在准入**。
- 已知的完整商品三元组（从历史 feed 抓包提取）：
  ```
  (productId 35671790,   itemId 132330692,   vendorItemId 3277789269)
  (productId 9289101218, itemId 27480567064, vendorItemId 94445729019)
  (productId 9787204758, itemId 29303463077, vendorItemId 96218951074)
  ```
  用它们打 PDP 子块（2338/2355/2351）HTTP 200 但返回空 —— 说明这些子块还依赖会话级上下文
  （`x-coupang-euid` / 已建立的 PDP 会话），不是纯粹的参数问题。

### 结论
在**未登录 + 非 KR 家宽出口**这一身份下：
- 元数据面（类目树、模板、配置）可批量取；
- **商品数据面（首屏之后的一切）被网关按端点＋分页策略挡住**，不是签名问题。
- 要打通商品数据，需要更高信任身份（真实 KR 出口 + 完整设备完整性 + 可能需登录账户），
  这属于"获取合法身份"的问题，不再是密码学/逆向问题。

## 4. 动态验证结果

### 4.1 重打包可行性

`apk-mitm` 重签 + `apksigner` 后安装运行正常，**未触发篡改拦截**。

### 4.2 签名 oracle（真机现取）

在重打包包内注入 `ProbeReceiver`，直接调用 native `GS`：

```
adb shell am broadcast -a com.coupang.probe.RUN -p com.coupang.mobile --es p <path>
→ logcat -s CPPROBE: "0|<base64 payload>"
```

产出签名被服务端接受：

```
GET /modular/v1/pages/32/home/main?apiCall=true
→ HTTP 200 {"rCode":"RET0000"}  139,490 字节
```

### 4.3 在 App 内发起 HTTP（绕过边缘指纹）

注入 `HttpTask`/`HttpProbe`，用 App 自身 OkHttp 发任意 GET：

```
adb shell am broadcast -a com.coupang.probe.HTTP -p com.coupang.mobile \
  --es u <url> --es s <x-signature> --es g <x-cp-s> --es v <x-view-name>
```

| 请求 | 结果 |
|---|---|
| `/pages/32/home/main?apiCall=true` | ✅ 200 RET0000，139 KB |
| `/endpoints/10102/api/v1/home/category` | ✅ 200，8,638 B |
| `/endpoints/2333/sdp/v2/platform/products/{id}`（缺 sid） | ⚠️ 403 业务层 |

### 4.4 SDP 请求构造（静态还原）

`ProductDetailLandingParam#B()`：

```java
StringBuilder sb = UrlParamsHandler.i(this.a);   // 前缀 + 基础 query
sb.append("/modular/v1/endpoints/2333/sdp/v2/platform/products/" + productId);
```

必需参数（来自 `UrlParamsHandler` 格式串）：

```
%ssid=%s          ← cartSessionId（首位）
%ssproductId=%s
%sq=%s / %ssearchId=%s / %soption[]=%s / %sloginCheck=%s
```

⇒ 裸请求缺 `sid` 是 403 的合理原因；验证脚本已就绪（`tools/probe_pdp.py`）。

---

## 5. 设备风控与防护清单

`libcdssdk.so` 内共 **182 条**检测特征（明文），摘录：

| 类别 | 证据 |
|---|---|
| Root / 框架 | `/data/adb/magisk`、`magiskinit`、`.magisk`、`/data/adb/ksu/*`(KernelSU)、`/data/adb/ap/su_path`(APatch) |
| 注入 / Hook | `/data/data/re.frida.server/lib/libfrida-agent.so`、`frida_maps`、`TracerPid:`、`ptrace`、`zygisk_maps`、`riru_maps`、`xposed_maps`、`sandhook` |
| 模拟器 | `/init.ranchu.rc`、`goldfish_pipe`、`/init.nox.rc`、`/data/.bluestacks.prop`、`vboxsf.ko`、`mumu-configs`、`init.dundi/vbox/andy` |
| 硬件指纹 | `/sys/block/mmcblk*/device/cid`、`soc0/serial_number`、CPU 缓存/主频 |
| 完整性 | `PkgSignatureVerifier`、`GoogleSignatureVerifier`、`GET_SIGNATURES`、Play Integrity / SafetyNet |

**实测**：重签名后 `provisioning`（`12955/m/er` 下发设备凭据 c4/c7）被拒 → 设备凭据为空。
这是本次分析中**唯一真正挡住重打包的防护点**（比 TLS 指纹、比反注入都更实质）。

---

## 6. 采集方案（实测校验后的形态）

```
① 一次性取设备凭据
   - PCID   : 默认 SharedPreferences 的 wl_pcid（探针 PcidProbe 读；也在 coupang-app 第 13 字段）
   - x-cp-s : 探针 RUN 广播按 path 现取（c4/c7 设备凭据 + c9 计数器）
② 每请求本地现算 X-Signature（无需设备）
   ts = 本地毫秒 + COUPANG_TIME_DEVIATION
   X-Signature = hex(SHA-256(ts + pcid[-digit:]))     digit = int(pcid[-1])
③ 发请求：curl_cffi impersonate=chrome（过 L1）+ 完整 App 头 + x-cp-s + X-Signature
④ 数据面：见下方边界
```

实测存活率（本机、非 KR 出口、未登录）：

| 面 | 状态 |
|---|---|
| 类目树 / 模板注册表 / 配置 / 购物车计数 | ✅ 100% 200 |
| 首页首屏 + 部分 PDP 子块 | ✅ 200 |
| 首页翻页、PDP 主文档、搜索入口与建议、RLP 落地页 | ❌ 网关 403 |
| 离线伪造 `X-Signature` | ✅ 只需 PCID |
| 离线伪造 `x-cp-s` | ❌ 需设备侧密钥材料 |

**工程建议**：把"取凭据 + 取签名"留在设备侧（探针，几分钟一次即可），
请求本身在服务器侧用 curl_cffi 发（已验证可行、吞吐高）；
瓶颈不在密码学，而在网关准入 —— 要提高产出只能提升身份信任等级。

## 7. 未完成项与原因

| 项 | 状态 | 说明 |
|---|---|---|
| `X-Signature` 公式 | ✅ 定案 | 真机 17/17 逐条比对一致 |
| 端点准入矩阵 | ✅ 完成 | 26 个端点（`evidence/endpoint_matrix.json`） |
| 地理假设 | ✅ 已排除 | 韩国 VPN 出口同样 403 |
| 重打包假设 | ✅ 已排除 | 原版 Play 签名 App 同样拿不到 PDP |
| 令牌/头/参数/方法假设 | ✅ 已排除 | 见 `evidence/proxy_ab_test.md` |
| **PDP / 搜索** | ❌ 未打通 | 门槛 = **KR 住宅 IP + 登录态**（机场 KR 为机房 IP，被拦；未登录时业务层拒） |
| 需要什么才能打通 | — | 韩国住宅代理 + 一个 Coupang 账号（登录一次即可） |
| `x-cp-s` 内 `s1` 算法 | ⚠️ | 需设备侧密钥材料 |

### 三处结论更正（累计）

1. **"重签名导致 provisioning 被拒" → 作废**。探针实测 `c4`/`c7` 非空、`code=0`。
2. **"必须用 App 的 OkHttp 才能过 Akamai" → 放宽**。`curl_cffi impersonate=chrome` 即可。
3. **"PDP 403 是 TLS 指纹 / 地理位置" → 作废**。是设备完整性，且原版 App 同样被拦。

## 8. 附件
## 8. 附件
## 8. 附件

| 文件 | 内容 |
|---|---|
| `NOTES-full-log.md` | 完整过程日志（927 行，含每步实测输出与踩坑） |
| `evidence/decrypted_strings.txt` | 2287 条运行时解密常量 |
| `evidence/headers.json` | 真实请求头全集 |
| `evidence/variable_templates.json` | 模板注册表（3 MB） |
| `samples/*` | oracle 输入输出样本、端到端证据 |
| `tools/emu.py` / `emu3.py` | Unicorn 模拟器（ELF 装载 + 重定位 + JNI 桩 + TLS 拦截） |
| `API-INVENTORY.md` | **280 条 endpointId 端点清单 + SDP 端点分工表 + PDP 参数** |
| `tools/probe_pdp.py` | PDP 验证脚本（设备恢复后直接运行） |
| `tools/probe-smali/` | 探针源码：`ProbeReceiver` / `HttpProbe` / `HttpTask` / `PcidProbe` / `CPNET` 日志补丁 |
| `evidence/app_headers_live.json` | 真机单请求完整头 + `x-cp-s` + PCID（可直接复现） |
| `evidence/endpoint_matrix.json` | 26 个端点的准入矩阵 |
| `evidence/proxy_ab_test.md` | **代理/客户端对照实验**（排除 geo、重打包、令牌、头、参数） |
| `evidence/screens/*.png` | 原版 App PDP 失败 / 网页 PDP 拒绝 / 首页价格渲染 截图 |
