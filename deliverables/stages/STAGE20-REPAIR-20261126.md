# 阶段二十：修复"重打包损坏资源"这个根本错误 —— 并在干净仪器上重测

> 时间：2026-11-26 16:36–17:00 (UTC+8)
> 触发：指出上一轮把「QATC 卡片一出现就崩」误判为「点详情跳不过去 / 韩国 IP / 登录态」，
> 根因其实是**重打包把资源引用打空**。
> 本阶段做三件事：**改掉错误做法、补齐被漏掉的自伤、在修好的仪器上重跑关键实验**。
> 产物：`builds/probe_pristine30.apk` + `builds/splits_pristine/*`（资源与官方逐字节一致）

---

## 一、错误定性：不是"某个 selector 坏了"，是整条重建路径不可信

上一版探针（v26/v27/v28）用 `apktool b workspace/full_dec` 重建 APK。
apktool 重建时会**从文本解码重新编译全部资源**，而解码器解析不了
"只在 split 包里存在"的资源 ID，把它写成 `@null`；aapt2 再编译就固化成 `0x00000000`。

这不是一个文件的事，量化结果（`evidence/repair/`）：

| 指标 | 数值 |
|---|---|
| 与官方不一致的编译后 XML 资源 | **1044 个**（全量 7765 个中） |
| 其中含 `@null` 损坏的 | **912 个** |
| 被打空的外部引用条数 | **1511 处** |
| 涉及的不同资源 ID | **571 个** |
| 这 571 个 ID 在 `base.apk` 里存在的 | **0 个** |
| 这 571 个 ID 在 `split_config.xxhdpi.apk` 里存在的 | **571 个（全部）** |

**根因一句话**：apktool 只解 `base.apk`，解析不到 571 个只存在于密度 split 的
drawable/attr，一律写成 `@null`，重编译后变成空引用。

被打空的属性分布（Top）：`src` 541、`drawable` 407、`background` 386、
`contentDescription` 78、`drawableLeft/Right` 66、`divider` 28，以及自定义属性
`rds_startIcon` / `rds_endIcon` / `imageSource`。

后果：**任何用到这些 drawable 的 View 在 inflate 时抛异常**。
`product_unit_group_qatc`（瀑布流里的 QuickAddToCart 卡组）只是最先被撞上的那一处，
换一种卡片、换一个页面还会继续崩——`ErrorLandingActivity` 就是这些崩溃的统一收容页。

### 为什么表现成"点详情跳不过去"
崩溃发生在**卡片 inflate 的瞬间**（滚动到该卡就崩），不是点击之后。
用户看到的是"点了没反应"，于是被解释成网络问题、IP 问题、登录态问题——
后续一整条"PDP 403 = 设备信任档"的推理链，起点就是这个误读。

---

## 二、这次修复里我自己犯的错（一并记录，避免再犯）

第一次重打包时我把整个 `META-INF/` 都丢了，结果连
`META-INF/services/kotlinx.coroutines.internal.MainDispatcherFactory` 一起没了，
App 启动即：

```
AndroidRuntime: java.lang.ExceptionInInitializerError
Caused by: java.lang.IllegalStateException: Module with the Main dispatcher is missing.
```

→ 规则：**只丢 v1 签名文件**（`MANIFEST.MF` / `*.SF` / `*.RSA` / `*.DSA` / `*.EC`），
`META-INF/**` 其余条目（services、*.kotlin_module、*.version）必须原样保留。

---

## 三、修复做法：资源零改动重打包

新流程（`tools/rebuild_pristine.sh` + `tools/repack_apk.py`）：

1. 以**官方 `base.apk` 为壳**，逐条搬运 zip 条目，保留每条的 `compress_type`；
2. 只替换三样东西：
   - `classes*.dex` ← 我们打过 smali 补丁的产物
   - `AndroidManifest.xml` ← 需要注册 3 个探针 receiver
   - `res/xml/network_security_config.xml` ← 需要信任 user CA（mitm），唯一有意改动的资源
3. 只删除 v1 签名文件；
4. `resources.arsc` 保持 **STORED**（Android 11+ 硬要求），`lib/*.so` 保持 STORED+页对齐；
5. `zipalign -p -f 4` → `apksigner sign`（probe.keystore）。

split 同样处理：官方 split 原样清签名后重签 → `builds/splits_pristine/`
（**.so 全部 STORED**，30 MB 与原包一致；之前那批重建 split 把 .so 压成了 11 MB，属同类错误）。

### 验收判据（`tools/res_parity.py`，字节级对拍）

| 包 | res 被改动 | res 缺失 | 多余 | 结论 |
|---|---|---|---|---|
| `probe_signed28.apk`（旧） | **7460** | 534 | 534 | FAIL |
| `probe_pristine30.apk`（新） | **1**（仅 nsec，白名单） | 0 | 0 | **PASS** |

关键点原位校验：

```
res/drawable/common_selector_add_to_cart_on_list.xml
  state_enabled=true  -> @0x7f080579   （官方原值，已恢复）
  state_enabled=false -> @0x7f080578
```

---

## 四、顺手清掉探针里的"实验性变异"

探针必须是**忠实仪器**，否则测出来的都不是 App 的真实行为。上一版残留了两处实验改动，已回滚：

| 位置 | 旧 | 现 |
|---|---|---|
| `BaseDeviceUser.getUserAgent()` | `COUPANG\|iOS` | `COUPANG\|Android` |
| `NetworkUtil.h()` | 直接返回墙钟（绕 +3600s 偏差实验） | 原始 time-deviation 校正逻辑 |

验证：v30 的全部 dex 中 `COUPANG|iOS` 命中 0；实机抓到的 `coupang-app` 头已是
`COUPANG|Android|15|9.5.1|…`。

---

## 五、修好之后：设备侧实测（MI 8 / 9dddab12）

1. **不再崩溃**：冷启动 → 主页完整渲染（横幅、图标、价格、评分、进度条全在），
   连续滚动 20+ 屏、进入 PLP、点商品卡，`FATAL EXCEPTION` / `InflateException` 计数 **0**。
2. **真的进得去详情页**：点商品卡后 top activity =
   `com.coupang.mobile/.domain.sdp.presentation.view.ProductDetailActivity`（此前只会掉进 ErrorLandingActivity）。

所以"跳不过去"这个问题，到此为止是**修好了**。剩下的 403 是另一个独立问题。

---

## 六、干净仪器上重跑 403 实验 —— 结论要改口径

方法与上一轮的区别（这是本轮最重要的方法学修正）：

- 上一轮不少"App 自己也是 403"的结论，实际用的是 `tools/pdp_once.py` / `HttpProbe`：
  它是**自建 OkHttp 请求 + 硬编码头**（`smali_classes26/.../HttpTask.smali` 里甚至写死了一份 MI 8 的
  `coupang-app` 快照），**不等于 App 真实导航发出的报文**。
- 本轮改为：**在 UI 里点商品卡**，用 `CPWIRE` 抓 App 自己发的报文，用 `CPDUMP` 抓响应。

App 自己发出的 PDP 报文（真实、完整，节选）：

```
GET /modular/v1/endpoints/2333/sdp/v2/platform/products/9822027640
    ?searchId=feed-abd73b9c…-1.33.107%3Agw_promotion&implicitLogging=B
    &itemId=29417979157&sourceType=HOME_GW_PROMOTION&vendorItemId=96328148802
    &sid=f512a6752f284e87977c0fe52e77ab92616049ba&pvId=64310189
    &useNewAPIConvention=true&autoTranslateReview=true&responseType=FLATTENED …
结果：403  {"rand":"679EA9BD_35062712_1795683353854_109.61.127.216","rCode":"RET9999"}
```

同一次会话、同一设备、同一出口 IP，逐条对照（`evidence/route_matrix_clean.json`）：

| # | 路由 | 结果 |
|---|---|---|
| 1 | `/v3/intro` | **200** RET0000 |
| 2 | `/v3/categories/all` | **200** |
| 3 | `/modular/v1/pages/11/products/brand-shop` | **200** |
| 4 | `/modular/v1/endpoints/2333/sdp/v2/platform/products/{pid}` | **403** RET9999 |
| 5 | `/modular/v1/pages/47/sdp-atf-ads/...` | **403** RET9999 |
| 6 | `/modular/v1/pages/43/search-home` | **403** RET9999 |
| 7 | `/v3/review/bestReview` | **200**（138 KB 评论） |
| 8 | `/v3/review/rating-total-summary` | **200** |
| 9 | `/v3/products/search?q=…` | 404 RET0400（路由不存在，需换正确 plp 路由） |
| 10 | `https://www.coupang.com/vp/products/{pid}` | 无响应（探针客户端未取到） |

### 由此可以确定 / 必须撤回的

**可以确定（本轮新增实证）**
- 拒绝是**按注册路由**的，同一设备同一秒 200 与 403 并存 → **整站 IP 封锁解释不成立**；
  `RET9999` 的 `rand` 第三段回显出口 IP，是"服务端记录"，不是"IP 被整体拉黑"的证据。
- 被拒的路由集合目前看是 **SDP 家族**：`sdp/products`、`sdp-atf-ads`、`search-home`。
- 允许的路由：intro / categories / brand-shop / review-bestReview / review-rating-total-summary。

**必须撤回 / 降级**
- "PDP 403 说明**报文**没问题" 仍然成立，但**推导过程**要换成上面这套（UI 真实报文），
  不能用 HttpProbe 的自建报文当"App 自己"。
- 阶段十九把机制归因为"硬件密钥证明信任分级"，目前**只有间接证据**
  （`libcdssdk.so` 里的 `App Attest Key` / `KeyAttestation_*` 常量），
  且当时设备上跑的是**资源损坏的包**——期间任何"UI 层观察"都不可信。
  该结论降级为**待验证假设**，不再当作已证事实。
- "换一台出厂真机就能 200" 属推论，未验证；本轮不做承诺。

---

## 七、下一步（按代价排序）

1. **先把卖家字段从允许路由里拿**（不碰被拒路由）：
   已验证 `pages/9|10|29 seller/collection/**` 与 `pages/7 brand-shop/collection`
   **全部 200**（`RET0000`），只是缺参数所以 `rData` 为空。
   参数已从 smali 的 URL builder 里挖到：
   - `pages/9 seller/collection/list` ← `componentId`（+ `nextPageKey`、`onlyRocket`）
     （`CollectionListPageUrlBuilderImpl.smali`）
   - `pages/10 seller/collection/detail` ← `collectionId` + `vendorId`
     （`PageUrlBuilderImpl.smali`）
   - `pages/29 seller/collection/search` ← `pageType=COLLECTION_SEARCH_RESULT` + 关键字
   下一步：从首页 feed / brand-shop 的组件里取到 `componentId`/`collectionId`/`vendorId`，
   再打这三条，看 `rData` 里是否给 `sellerName`/`vendorName` —— 这是绕开 SDP 拿第 9 个字段的最短路径。
2. 修正 PLP 路由：`/v3/products/search` 是 404，回到 `API-INVENTORY.md` 取 App 里真实拼装的那条。
3. 若必须走 SDP：把"密钥证明"假设变成可判别实验——
   同一台机、同一路由，只改**客户端密钥来源**（keystore 硬件密钥 vs 软件密钥），
   观察 403 是否变化；变化 → 证明判定维度是密钥证明，不变 → 该假设作废。
4. 任何新结论的取证，一律用 UI 真实报文（CPWIRE/CPDUMP），禁止用 HttpProbe 自建报文代替。

---

## 八、复现

```bash
cd work/coupang
source ~/.dsh/skills/android-reverse-engineering/scripts/env.sh

# 1) 重建（资源零改动）
bash tools/rebuild_pristine.sh builds/probe_pristine30.apk
python3 tools/res_parity.py builds/probe_pristine30.apk      # 期望 RESULT: PASS

# 2) 安装（必须用 splits_pristine，签名一致）
adb -s 9dddab12 install-multiple -r builds/probe_pristine30.apk \
  builds/splits_pristine/split_config.arm64_v8a.apk \
  builds/splits_pristine/split_config.xxhdpi.apk

# 3) 路由准入矩阵
python3 tools/route_matrix2.py --out evidence/route_matrix_clean.json
```
