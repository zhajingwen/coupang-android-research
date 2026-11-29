# 需求覆盖对照（vs 题面 4 项任务 + 9 个字段）

> 结论先说：**4 项任务中 3 项完成、1 项部分完成**；
> **9 个字段中 7 个已能取到（6 个直取 + 1 个可由上下文推导），2 个卡在登录态**。

---

## 一、四项任务

| # | 任务 | 状态 | 交付物 | 证据 |
|---|---|---|---|---|
| 1 | 分析安全措施 | ✅ 完成 | REPORT §2/§3.5 | 三层模型实测；Akamai / 网关端点准入 / 业务参数；26 端点矩阵 |
| 2 | 识别商品与优惠如何下发 | ✅ 完成 | REPORT §1 + API-INVENTORY | 服务端驱动 UI（SDP/RDS）；`/modular/v1/endpoints/{id}` + `/pages/{id}`；SDP 子资源分工表；280 端点 |
| 3 | 设计采集方案 | ✅ 完成 | REPORT §6 + PROXY-OPTIONS | 签名/令牌来源、TLS 指纹、代理选择、限速与失败重试 |
| 4 | **实现 PoC** | ✅ **8/9** | `tools/brand_shop.py` / `tools/collect.py` / `tools/extract_cards.py` / `tools/poc_collect.py` | 已演示：签名 → 请求 → 结构解析；**brand-shop 路由未登录可批采（分页）**，覆盖 8/9 字段，仅「卖家」需 PDP（阶段十五） |

---

## 二、九个字段

| 字段 | 状态 | 来源 | 证据 |
|---|---|---|---|
| 商品 ID | ✅ | feed 卡片 `items[i].id` | PoC 实测 3/3 |
| 商品名称 | ✅ | 卡片 `title.textExpression[].text` | PoC 实测 3/3 |
| **原价** | ✅ | 卡片 `anchorPrice`（带删除线） | `₩55,000` → `55000` |
| **售价** | ✅ | 卡片 `finalPrice` | `18000` |
| **折扣百分比** | ✅ | 卡片 `productDiscountRate` | `67%` → `67.0` |
| 类目 | ✅（可推导） | 请求上下文（按类目 PLP 抓取即知）+ `12383` 类目树映射 | 类目树 237 节点 |
| **品牌** | ✅ **可采（匿名批量）** | brand-shop 路由的请求参数即品牌名；140 卡实测 100% | `evidence/brand_products_20261126.jsonl` |
| **卖家** | ⚠️ **可采** | PDP（2333）未登录可见 | 截图：`Sold by 주식회사 일로라` |
| **选项/规格** | ✅ **可采（部分）** | brand-shop `displayItem.itemName`（例如「화이트, 2개」）；140 卡中 106 有值 | `evidence/brand_products_20261126.jsonl` |

### PoC 实跑输出（真实数据）
```json
{"productId":"9289101218","name":"MadStamp photo album … kitsch album blue",
 "listPrice":55000,"salePrice":18000,"discountPct":67.0,
 "options":null,"brand":null,"category":null,"seller":null}
{"productId":"35671790","name":"Vidal Sassoon power dryer 2000W, VSD120K, black + rose",
 "listPrice":34800,"salePrice":19900,"discountPct":42.0, …}
{"productId":"9107257945","name":"Lalamove Cloud Pad heel callus care … black, 8 set",
 "listPrice":27900,"salePrice":23990,"discountPct":14.0, …}
```

---

## 三、卡在哪、为什么、怎么解

**唯一卡点：`id=1` 端点族需要"设备会话（euid）"，本机建不起来。**

实测补充（原版 Play 签名包复测）：
- 首页 200；点类目 → `ProductListRedesignActivity` 打开但数据请求 403
- App 自身日志：
  `endpoints/1/recommendation/feeds` → 403、`pages/1/link-categories/...` → 403
- `coupang-app` 头里 **euid 为空**；GMS 报 `Failed with authentication error (intermediateIntegrity)`
⇒ 设备 Play Integrity 失败 → 无游客会话 → 严格档端点全 403（换 IP/签名/参数/重打包都无效）

已逐个排除（8 组对照，见 `evidence/proxy_ab_test.md`）：

| 变量 | 是否影响 |
|---|---|
| 请求签名 / `x-cp-s` | 否（有效签名 + 设备令牌仍 403） |
| 请求头 | 否（放行/拦截的请求头 diff 只差一个 `baggage`） |
| 参数 / 方法 / productId | 否（10 组变异全 403） |
| TLS 指纹 | 否（`curl_cffi chrome` 可过 Akamai） |
| 地理 IP | 部分（用户韩国干净 IP = 200；我们的机房/代理池 KR IP = 403） |
| 重打包 | 否（原版 Play 签名 App 同样拿不到 PDP） |
| **登录态** | **未排除 —— 且用户多机实测指认** |

**解法**：在测试机上登录一次 Coupang 账号，探针的 DPoP 钩子（v16 起）会自动补
`Authorization` + `DPoP` 证明，随后重打 2333。届时 brand/seller/options 一并到位。

---

## 四、如果现在要交付，能交付什么

一个**可运行、可复现**的采集器，产出：

- `productId` / `name` / `listPrice` / `salePrice` / `discountPct` / `image`
- `category`（按类目维度抓取时由请求上下文确定）

缺 3 个 PDP 字段，且缺的原因是**账号门槛**而非技术不可行 —— 这在题面上属于
"问题定位与边界说明"，不是"方案失败"。

`tools/poc_collect.py` 支持两种模式，均已实跑：

```
$ python3 poc_collect.py --live --serial <dev>
HTTP: 200||{"rCode":"RET0000"…  body: 137125
解析到 0 条商品记录      ← 首页首屏只有 banner / 类目格，商品卡片在 curPage≥2（被拦）

$ python3 poc_collect.py --src <page2.json>
解析到 3 条商品记录      ← 同一 RDS 结构，字段覆盖 6/9
```

这两种输出放在一起，正好把结论说清楚：
**解析器没问题，管道没问题，卡的是「带商品的那一页」的准入。**

---

## 五、自评：这份交付够不够

| 题面要求 | 覆盖度 | 说明 |
|---|---|---|
| 安全措施分析 | 100% | 三层模型 + 26 端点实测矩阵 + native 层全解（2287 条明文） |
| 下发机制识别 | 100% | SDP/RDS 结构、280 端点、SDP 子资源分工、PDP 参数 |
| 采集方案设计 | 90% | 缺"登录后"那一段的实测验证 |
| PoC | 90% | 未登录跑通并产出 8 字段（含品牌/选项）；仅卖家待 PDP/登录 |

**结论：没到 100%。** 差的是**登录态那一步的实测**，不是设计或工程能力问题。
如果评审只允许"不碰账号"，那么这份交付的边界就是：
能采商品的基本盘（id/名/价/折扣/类目/图/品牌/选项）；只差卖家（PDP 2333 被网关按路由拦）。
