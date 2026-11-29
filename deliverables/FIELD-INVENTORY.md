# 字段盘点（三处数据源的实测结果）

数据源三处，字段密度差异极大：

| 数据源 | 体积 | 字段路径数 | 商品字段 |
|---|---|---|---|
| 首页首屏 `pages/32/home/main?apiCall=true` | 137 KB | 1,339（去埋点噪音后 213） | **0** |
| 商品卡片（首页翻页/PLP 的 `productUnitItems`） | 每卡 ~84 叶子 | 业务字段 6 个 | 5 个 |
| PDP（2333，RDS 组件流） | 未获取 | 组件类型决定 | 品牌/卖家/选项只在这里 |

---

## 1. 首页首屏：只有"壳"，没有商品

实测（`/tmp/home_now.json`，137 KB）关键计数：

```
productUnitItems: 0    productId: 0    finalPrice: 0    anchorPrice: 0
productSalePrice: 0    productDiscountRate: 0    vendorItemId: 0    itemId: 0
brandName: 0           sellerName: 0    rating: 0      reviewCount: 0
categoryId: 43
```

213 个业务字段全是这几类：

| 类别 | 代表字段 | 样例 |
|---|---|---|
| 轮播 banner | `viewPagerItems.data.items[].content.viewPageItemImage.data.url` | `https://image10.coupangcdn.com/...` |
| 类目宫格 | `links[].name` / `categoryType` / `requestUri` / `resource.iconUrl` | `Coupang Play` / `coupang_play` / `coupang://webview?...` |
| 搜索框 | `header.searchBarPlaceholder[].data.text` | `Search in ` |
| **懒加载入口** | `requestUris.asyncProductUris` | `{"lapsePromotionWidgetData": "/modular/v1/endpoints/125728/..."}` |

⇒ 首屏是**版式骨架**，商品靠异步子请求/翻页填充。

## 2. 商品卡片：一张卡 84 个叶子字段，业务只占 6 个

（取自历史抓包 `_modular_v1_pages_32_home_main_curPage_2_*.bin`，结构与 PLP 一致）

| 字段路径 | 含义 | 实测样例 |
|---|---|---|
| `items[i].id` | **productId** | `9289101218` |
| `title.data.textExpression[].data.text` | **名称** | `MadStamp photo album … kitsch album blue` |
| `productDiscountRate.…data.text` | **折扣%** | `67%` |
| `anchorPrice.…data.text` | **原价**（带删除线） | `₩55,000` |
| `finalPrice.…data.text` | **售价** | `₩18,000` |
| `productImage.data.url` | 主图 | `vendor_inventory/5d16/….JPG` |
| 其余 78 个 | 样式/埋点：`textColor`、`size`、`cornerRadius`、`maxLines`… | — |

**卡片里没有**：品牌、卖家、选项、评分（部分 widget 有 `rating`，非稳定）、类目 id。

## 3. PDP：品牌/卖家/选项只在这里，且是"组件"不是固定字段

PDP 也是服务端驱动 UI：`ProductDetailResponse$Data` 只包一个
`ProductDetail`（String / List / Map / Property 这些通用类型），
真正的品牌/卖家/选项由**组件类型**决定，渲染类可以佐证：

- 品牌：`SdpDirectPurchase` 的 `brandName`
- 卖家：`domain/sdp/business/sellerinfo/**` 下的
  `StoreSellerInfoView` / `NewStoreSellerInfoView` / `SellerInfoOfJikguV2View`
  → 字段名 `sellerName`、`vendorName`
- 选项：`OpenAllOptionBottomSheetParams.optionList` + `TabSelector`（Size / Color 两级选择器）

⇒ 想拿到这三个，必须**拿到 2333 的响应体**，靠猜字段名没用。

---

## 4. 对应题面 9 个字段的覆盖

| 字段 | 卡片 | PDP | 现状 |
|---|---|---|---|
| 商品 ID | ✅ `id` | ✅ | 可采 |
| 名称 | ✅ `title` | ✅ | 可采 |
| 原价 | ✅ `anchorPrice` | ✅（含 WOW/基础两档） | 可采 |
| 售价 | ✅ `finalPrice` | ✅ | 可采 |
| 折扣% | ✅ `productDiscountRate` | ✅ | 可采 |
| 类目 | ❌ | ✅ | 可由抓取上下文补 |
| **品牌** | ❌ | ✅ | **只能 PDP** |
| **卖家** | ❌ | ✅ | **只能 PDP** |
| **选项/规格** | ❌ | ✅ | **只能 PDP** |

## 5. 结论与建议

- 只做"商品 + 价格监控"：**卡片数据够用**（5/9 + 类目可推导），
  但当前翻页被拦，需要先解决分页；
- 题面要求品牌/卖家/选项：**绕不开 PDP**，必须继续打 SDP。

两条路的成本对比：
| 路线 | 还差什么 |
|---|---|
| 走卡片/翻页 | 分页 `curPage≥2` 仍 403；需验证 App 修复后能否翻页 |
| 走 PDP | SDP 模块现在落到 `ErrorLandingActivity`，需定位其请求未发出的原因 |

**验证结果（已做）**：
- 探针打 `curPage=2` → **403**（`rand` 回显韩国机房 IP）
- App 自身滚动触发翻页 → 落到 `ErrorLandingActivity`（"Unable to access the app temporarily."）
- 说明**翻页与 PDP 是同一条被拦的路径**，App 修复只解决了首屏

**建议**：继续打，但优先级调整——
1. **先翻页**：一次解决"批量商品 + 价格"（5/9 字段），性价比最高
2. **再 PDP**：补齐品牌/卖家/选项（3/9）

两条路断在同一处，很可能共享同一个准入判定，所以修好一条往往等于通两条。

---

# 6. 新增数据源（阶段十五，2026-11-26）：brand-shop 页

`GET /modular/v1/pages/11/products/brand-shop?brandName=<品牌>[&keyword=][&sortType=][&nextPageKey=123|N]`

未登录即 200，返回**结构化**商品卡（不是 RDS 文本表达式，直接可解析）：

```
rData.entityList[i].type == "PRODUCT_VITAMIN"
  → entity.displayItem
      id            productId       9724755552
      itemId        29101641029
      vendorItemId  93821536847
      title         나이키 에브리데이 쿠션 … 양말(2세트 6켤레), 화이트, 2개
      itemName      화이트, 2개                 ← 选项
      originalPrice ["44,000","원"]             ← 原价
      salesPrice    ["18,900","원"]             ← 售价
      discountRate  "57%" / discountRateValue 57
      ratingAverage 5.0 / ratingCount "(5,346)"
      thumbnailSquare / thumbnailPanorama
      soldOut       false
```

与旧数据源对比：

| 数据源 | 结构 | 单页商品数 | 分页 | 覆盖率（140 卡实测） |
|---|---|---|---|---|
| 首页首屏 `pages/32/home/main` | RDS 版式骨架 | **0** | — | 无商品 |
| 首页 feed `curPage≥2` | RDS + `productUnitItems` | 0–20（仅 travel 等少数 widget） | ✅ | title/售价 100%，原价/折扣 0%（widget 决定） |
| **brand-shop** | **`displayItem` 平面结构** | **20** | ✅ `nextPageKey=123\|N` | title/售价/ID/评分 **140/140**，原价/折扣 122/140，选项 106/140 |
| PDP `endpoints/2333` | 组件流 | — | — | 仍 403 |

⇒ 现在做"商品 + 价格监控"完全不需要 PDP；只有**卖家**字段仍必须 PDP。
