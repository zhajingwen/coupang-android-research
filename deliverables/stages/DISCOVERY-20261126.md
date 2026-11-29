# 阶段十五：翻页"被拦"是误判 + 发现可匿名批量取商品的 brand-shop 路由

> 时间：2026-11-26 11:25–12:05 (UTC+8)
> 设备：MI 8 / 定制 Android 15（未登录、未换机、未换 IP 段）
> 结论级别：**已实测复现**（脚本可重跑，见 §7）

本阶段推翻两条旧结论，并新增一条可直接用于采集的合法路由。

---

## 一、推翻①：翻页（curPage≥2）从来没有被拦

旧结论（`FINAL-STATUS.md` §2.1 / `endpoint_matrix.json` / `FIELD-INVENTORY.md` §5）：
> `pages/32/home/main?curPage=2` → 403 rand ⇒ "首屏免费、翻页收费"

实测（同一台设备、同一套头、同一签名管线）：

| 请求 | 结果 |
|---|---|
| `pages/32/home/main?apiCall=true` | 200 / 137,484 B |
| `pages/32/home/main?curPage=2&apiCall=true&nextPageKey=`（**无 sid**） | **200 / 137,438 B** |
| `pages/32/home/main?curPage=2&cartSessionId=<fresh sid>&…` | **200 / 137,494 B** |
| `curPage=3…9` 连续翻页 | **全部 200**（每页 3.9–293 KB 不等） |
| `curPage=10…19`（跟随 `nextPageKey` 链） | **全部 200**，直到 `nextPageKey` 为空（feed 结束） |

⇒ 403 的真实原因是**旧探针的 `nextPageKey` 取值/参数组合**，不是端点准入。
`endpoint_matrix.json` 里那一行"翻页被拦"是**探针侧缺陷**，已作废。

## 二、推翻②：`sid` 的真实来源与作用

`/v3/intro` 的响应体里带一个 `rData.sid`（40 hex 字符）：

```json
{"rCode":"RET0000","rMessage":"Success","rData":{"sid":"359482ebc21d4543a622806784f7346a4f00c844", ...}}
```

- App 把它当作 `cartSessionId` / `sid` 塞进后续所有内容请求；
- 用**旧的/外来的** sid 打内容端点 → 403 `rand`（这正是"翻页被拦"的由来之一）；
- 用**本次 intro 现取**的 sid → 200。
- 但 sid **不是**翻页的必要条件（无 sid 的 curPage=2 也是 200），它只是"会话上下文"，缺失时部分内容端点会退化成 403 或空壳。

## 三、准入粒度是"**路由**"，不是 endpointId / pageId

旧结论说"端点级准入"。实测更精确：**按注册路由（route）判定**，与数字 id 无关。

| 请求 | 结果 | 说明 |
|---|---|---|
| `pages/1/home/main` | 200 `RET0002`（Not matched pageMapping） | id=1 不被拦，是资源名不存在 |
| `pages/32/link-categories` | 200 `RET0002` | id=32 不被拦 |
| `endpoints/2333/nonexistent-junk` | 404 `RET9999` | 2333 前缀不被拦 |
| `endpoints/2333/sdp/v2/platform/products/{id}` | **403 rand** | 该**具体路由**被拦 |
| `pages/1/link-categories/components/{cid}` | **403 rand** | 该具体路由被拦 |
| `pages/43/search-home` | **403 rand** | 同上 |
| `v3/products?keyword=` / `v3/categories/home` / `v3/sections` | **403 rand** | 同上 |
| `pages/11/products/brand-shop?brandName=` | **200（有商品）** | 该具体路由放行 |

⇒ 网关维护的是一张**路由→准入策略**表；"产品域"并非整体封禁。

## 四、新增能力：brand-shop 路由 = 可匿名分页的商品列表

`/modular/v1/pages/11/products/brand-shop?brandName=<品牌>` 未登录即 200，
且**返回结构化商品卡**（`entityList[i].type == PRODUCT_VITAMIN` → `entity.displayItem`）：

```json
{"id":"9724755552","itemId":"29101641029","vendorItemId":"93821536847",
 "title":"나이키 에브리데이 쿠션 트레이닝 앵클 샥스 …",
 "itemName":"화이트, 2개",                       ← 选项
 "originalPrice":["44,000","원"],                ← 原价
 "salesPrice":["18,900","원"],                   ← 售价
 "discountRate":"57%", "discountRateValue":57,   ← 折扣
 "ratingAverage":5.0, "ratingCount":"(5,346)",
 "thumbnailSquare":"https://thumbnail.coupangcdn.com/…",
 "soldOut":false}
```

分页与检索：

| 能力 | 用法 | 实测 |
|---|---|---|
| 分页 | 回传 `nextPageKey`（格式 `123\|20`，`123` 固定前缀 + 偏移） | ✅ 连续 3 页无重复、无断档 |
| 品牌内检索 | `&keyword=<韩文关键词>` | ✅ 200 / 30 张卡 |
| 排序 | `&sortType=LOW_PRICE` | ✅ 200 / 30 张卡 |
| 子组件 | `/pages/12/products/brand-shop/components/{componentId}?brandName=` | ✅ 200 |
| 品牌规模 | `rData.totalCount` | 나이키 **17,711** / 삼성전자 **8,118** / LG전자 **5,725** |

一次实测采集（3 品牌 × 2–3 页 = 140 张卡，全部唯一）：

| 字段 | 覆盖率 |
|---|---|
| title / salesPrice / productId / itemId / vendorItemId / thumbnail / ratingCount | 140/140 |
| originalPrice / discountRate | 122/140 |
| optionName（"颜色, 数量"） | 106/140 |

产物：`evidence/brand_products_20261126.jsonl`（140 行）。

### 题面 9 字段现状（更新）

| 字段 | 现在 | 来源 |
|---|---|---|
| 商品 ID / 名称 / 原价 / 售价 / 折扣% | ✅ | brand-shop `displayItem` |
| 选项/规格 | ✅（部分） | `displayItem.itemName` |
| 类目 | ✅ 可推导 | `v3/categories/all`（237 节点）+ 抓取上下文 |
| 品牌 | ✅ | 请求参数即品牌 |
| **卖家** | ❌ | 仅 PDP / seller 页（被拦或空） |

⇒ 9 字段里 **8 个可匿名采到**，只剩"卖家"必须走 2333 PDP 或 seller 页。

## 五、仍未解的唯一门槛：7 条被拦路由

| 路由 | 用途 | 状态 |
|---|---|---|
| `endpoints/2333/sdp/v2/platform/products/{id}` | PDP 主文档（卖家/品牌/详情） | 403 rand |
| `pages/1/link-categories/components/{cid}` | PLP 入口 | 403 rand |
| `pages/43/search-home` | 搜索首页 | 403 rand |
| `v3/products?keyword=` | 商品搜索 | 403 rand |
| `v3/categories/home` | 类目首页 | 403 rand |
| `v3/sections` | 分区配置 | 403 rand |
| `endpoints/12994/autocomplete` | 搜索补全 | 404（路由形态不同） |

本阶段新做的排除项（都在同一管线上做 A/B）：

| 变量 | 结果 | 结论 |
|---|---|---|
| `x-view-name` 屏幕绑定（`/search`、`/srp`、`/plp`、`/category/208725` 等 12 种） | 全部 403 rand | 不是"屏幕名匹配" |
| `x-coupang-euid` + `x-coupang-require-euid: true` | 403；且 `/v3/intro` **不下发** `x-coupang-euid` | 匿名无 euid 是正常状态（euid 属登录身份） |
| `x-coupang-global-device-uuid` | 403 | 非该维度 |
| `x-coupang-sec-token-binding` | 403 | 非该维度 |
| `Accept-Language: ko-KR` | 403 | 非语言 |
| POST 代替 GET | 403 | 非方法 |
| 路径变形（多段/少段/尾斜杠） | 404 或 403 | 路由形态已确认 |
| 换 sid（现取 vs 陈旧） | 均 403 | sid 不影响这些路由 |

结合旧证据（正版 Play 签名包同样 403、KR 移动住宅 IP 同样 403），
**剩余唯一未排除的变量仍然是"登录态/账号身份"**。

## 六、`X-Signature` 补充验证

PCID 末位为 `0` 时 `takeLast(0)=""`，于是 `X-Signature = HEX(SHA-256(X-Timestamp))`。
用真机抓包的 (X-Timestamp, X-Signature) 对做校验，**逐条命中**：

```
X-Timestamp : 1795664312729
X-Signature : 5a80d94a59f9fd46b554255a3b0c66a36ef9b1411d189549a2c87d71596f715a
SHA-256("1795664312729") = 5a80d94a…f715a  ✅
```

⇒ 该头连 PCID 都不需要（只要 PCID 末位是 0），可完全离线生成。

## 七、新增工具（都可重跑）

| 工具 | 作用 |
|---|---|
| `tools/hfetch.py` | 主机侧直连 cmapi：探针现取 `x-cp-s` + 离线算 `X-Signature`，打印状态/全部响应头/体 |
| `tools/dprobe.py` | 差分探针框架（同 path 变头/变方法/变 view 的 A/B） |
| `tools/route_matrix.py` | 30 条路由的准入矩阵，产出 `evidence/route_matrix_v2.json` |
| `tools/collect.py` | 首页 feed 分页器（intro→sid→curPage 链），落盘 `caps/pages/p*.json` |
| `tools/extract_cards.py` | 从 RDS 页面里抽 `productUnitItems` 商品卡（首页 feed 用） |
| `tools/brand_shop.py` | **brand-shop 采集器**：分页 + `displayItem` 结构化输出 `caps/brandshop_products.jsonl` |

运行（签名用真机 oracle，请求在主机侧发，省掉"每次都点手机"的成本）：

```bash
source /Users/test/.dsh/skills/android-reverse-engineering/scripts/env.sh
cd work/coupang
python3 tools/route_matrix.py                 # 门禁矩阵（约 30 次请求）
python3 tools/collect.py 20                   # 首页 20 页
python3 tools/extract_cards.py caps/pages     # 抽卡片
CP_SID=$(python3 - <<'P'
import sys;sys.path.insert(0,'tools')
from hfetch import build_headers,sig_for
from curl_cffi import requests as creq
p="/v3/intro?isSimpleCategory=true&executeType=N"
s=sig_for(p);h=build_headers(p);h["x-cp-s"]=s.split("|",1)[1].strip()
print(creq.get("https://cmapi.coupang.com"+p,headers=h,impersonate="chrome").json()["rData"]["sid"])
P
) && python3 tools/brand_shop.py "나이키" 5
```

## 八、下一步（按性价比排序）

1. **卖家字段**：登录一次后重打 `2333`（用 `brand-shop` 拿到的真实 `productId/itemId/vendorItemId` 做参数，
   不要再猜 id）；或试 seller 页 `pages/2/seller/store/webView`（当前对匿名返回空壳）。
2. **品牌种子**：brand-shop 需要品牌名；App 内没有品牌枚举路由（已确认），
   需用外部品牌表（KR 主流品牌清单）或从"类目→品牌"外部数据补齐。
3. **登录态验证脚本已就绪**：`HttpTask` 已接 `DpopAuthSchemeProvider`，
   登录后探针会自动补 `Authorization + DPoP`，无需改代码。
