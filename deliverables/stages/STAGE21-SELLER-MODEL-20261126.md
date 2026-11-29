# 阶段二十一：REA 拆解卖家数据模型 + 补掉正文盲点 + 三面同 IP 对照

> 时间：2026-11-26 17:08–17:20 (UTC+8)
> 设备：MI 8 / 9dddab12（probe_pristine30，已过 canary）
> 工具：REA（JADX headless provider，加载官方 `samples/base.apk`，66,612 类）+ 新 `tools/fetch_body.py`

---

## 一、先补仪器盲点：之前根本读不到响应正文

两个叠加缺陷，导致"看过响应"其实是幻觉：

| 缺陷 | 现象 | 后果 |
|---|---|---|
| `CPDUMP` 记的是**压缩后原始字节** | cmapi 响应是 br/gzip，日志里是乱码，`"productId"` 计数 = 0 | 曾据此判断"brand-shop 没有卖家字段"——结论碰巧对，但**当时的证据是无效的** |
| `CPHTTP` 是 `status\|\|body` 单行 | logcat 单条约 4 KB 上限 | 11.5 KB 的 brand-shop 只拿到前 8 KB，后面的字段全丢 |

探针里其实早就把**解码后**正文按 2000 字切片打到了 `CPBODY` 标签，只是一直没人用。
新增 `tools/fetch_body.py`：广播触发请求 → 收齐 `CPBODY` 切片 → 重组明文。

实测：

```
pages/11/products/brand-shop  → status=200 chunks=58  正文 114,517 字
v3/categories/all             → status=200 chunks=84  正文 167,153 字
m.coupang.com/vp/products/…   → status=403 chunks=58  正文   3,418 字
```

顺带否掉一条弯路：mitm 抓不到流量——MI 8 有 `tun0`（VPN 隧道），App 流量不走系统 `http_proxy`。

---

## 二、REA：卖家字段到底长在哪（三个类钉死）

用 REA 的 JADX provider 直接查官方原包（不是我们的重打包产物）：

### `com.coupang.mobile.domain.sdp.dto.SellerInfoItemDTO`
字段 13 个，全部是卖家信息：

```
sellerName(TextButtonInfo)  sellerNameLabel(List<TextAttributeVO>)
sellerDetailInfo(SellerDetailInfo)      sellerRegionInfo(SellerRegionInfo)
sellerReviewInfo(SellerReviewInfo)      sellerStore(TextButtonInfo)
sellerLink(RdsTextViewVO)               sellerBadge(ProductDetailImage)
brandLabel / brandInfoIcon / brandValidationPopup / dividerStyle / style
```

⇒ 卖家名出自 **`domain.sdp.dto`**，即 SDP（商品详情）报文，和被 403 的那条路由同族。

### `com.coupang.mobile.domain.seller.kotlin.model.dto.SellerListHeaderEntity`（CLP 卖家集合页头部）
```
viewType, totalCount, totalCountText, filter, style, logging,
isCheckedRocket, isDisplayRocketFilter
```
**没有 sellerName**。

### `com.coupang.mobile.domain.seller.kotlin.model.dto.SellerCollectionEntity`（集合卡片）
```
title, viewType, sellerViewType, groupId, groupName, groupType,
price, badges, image, tagImage, sellerStore(IconTextVO), requestUri, style, logging
```
**没有 sellerName**，只有一个 `sellerStore` 文本蛋。

⇒ **撤回我上一轮的建议**："走 `pages/10 seller/collection/detail` 拿卖家名"不成立——
那条路由虽然 200，但它的报文模型里根本没有卖名字段。这不是猜的，是 DTO 字段级证据。

---

## 三、brand-shop 到底给了哪些字段（真实正文，114 KB）

`displayItem` 顶层键（完整）：

```
adultProduct, badges, discountRateValue, displayAttribute, farfetch,
fullThumbnailTarget, id, itemId, itemProductId, itemName, lowestPrice,
originalPrice, pricingDiscountBadgeInfo, promiseDeliveryDate,
ratingAverage, ratingCount, salesCountText, salesPrice, salesPricePrefix,
searchId, snsDiscountRate, soldOut, subscribable, thumbnailPanorama,
thumbnailSquare, title, vendorItemId, wowOnlyInstantDiscountRate
```

`"sellerName"` / `"vendorName"` / `"vendorId"` / `"sellerId"` 出现次数 **全为 0**，
`"vendorItemId"` 60 次。

⇒ 题面 9 字段里，能稳定从允许路由拿到的仍是最多 8 个；第 9 个（卖家）只能在 SDP 里。

---

## 四、三面同 IP 对照：把"客户端身份"这条排除掉

三个**互不相同**的客户端，同一部手机、同一个出口 IP：

| 被测面 | 客户端身份 | 请求签名 | 结果 | 回显 IP |
|---|---|---|---|---|
| cmapi `pages/11 brand-shop` | 我们的探针（自签） | 有（X-Signature + x-cp-s） | **200** | — |
| cmapi `v3/categories/all` | 同上 | 有 | **200** | — |
| cmapi `endpoints/2333 sdp/products` | 同上（且是真机 UI 导航发的） | 有 | **403** RET9999 | `109.61.127.216` |
| `m.coupang.com/vp/products/…` | **Lineage 浏览器，零 App 身份** | **无** | **403**「You don't have permission」 | `109.61.127.216` |

两条回显 IP **完全一致**（`109.61.127.216`）。

这张表的意义：
- 一个**完全没有任何 App 身份、没有签名头**的浏览器，在同一个商品详情资源上被同样拒绝；
- 同一个 App 在**同一次会话、同一秒**，浏览类资源是 200；
- 所以"拒绝"不是由"我们的重打包/自签名/平台声明"造成的——浏览器连这些都没有，待遇一样。

同时它也**不能**证明"设备硬件证明"是判定维度：浏览器本来就没有证明，
"没证明 → 拒绝"与"IP 风险 → 拒绝"在该观测上不可区分。

---

## 五、当前竞争假设与判别实验（只允许动一个变量）

| 假设 | 预测 | 现状 |
|---|---|---|
| H1 出口 IP / 地区风险分档，商品详情类资源阈值更高 | 换干净住宅 KR 出口 → PDP 200；同 IP 下换任何客户端都 403 | 与已观测**完全一致** |
| H2 客户端硬件密钥证明（阶段十九） | 同 IP 下**未受信任客户端一律 403**，受信任设备 200 | 也一致；但缺"受信任设备在同 IP 下 200"的自测证据 |
| H3 我们的重打包/自签名导致 | 换官方原包（同机同 IP）应 200 | **已被浏览器实验削弱**，但未直接测 |

判别实验（按代价排序，每次只动一个变量）：

1. **官方原包 + 同机同 IP**（最直接，但要清数据）
   `adb uninstall` → 安装官方 `samples/base.apk` + 官方 split（官方签名）→ 走 UI 点商品卡。
   - 200 ⇒ H3 成立：问题在我们改造物；立刻回头查签名/清单差异。
   - 403 ⇒ H3 作废，在 H1/H2 之间继续。
   代价：会清掉 App 数据（c4/c7 设备身份、sid）。需先确认是否接受。

2. **同 IP 的受信任设备**（用户的 iPhone，同一网络）
   iPhone 打开同一个 `productId` → 能看卖家 ⇒ H2 成立、H1 作废；同样 403 ⇒ H1 成立。

3. **换出口**（需要住宅级 KR 出口；机房代理已验证无效，见 `PROXY-OPTIONS.md`）

---

## 六、本轮产出的工具

| 文件 | 作用 |
|---|---|
| `tools/fetch_body.py` | 经 App 自身 OkHttp 取**完整解码正文**（重组 `CPBODY` 2000 字切片），支持 `--out` / `--grep` |
| `tools/route_matrix2.py` | 路由准入矩阵（每条前后清 logcat + 轮询，避免上一轮的错位） |
| `tools/canary.sh` | 仪器自检门禁（资源对拍 / 无崩溃 / 首屏有内容 / 基线路由 200 / 不是兜底页） |

复现：

```bash
python3 tools/fetch_body.py "https://cmapi.coupang.com/modular/v1/pages/11/products/brand-shop?brandName=%EB%82%98%EC%9D%B4%ED%82%A4" \
  --out /tmp/brandshop.json --grep sellerName,vendorName,sellerId,vendorId
```
