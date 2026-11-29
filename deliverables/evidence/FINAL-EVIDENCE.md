# 收官证据清单（按结论分类）

## 1. 签名已还原
| 证据 | 文件 |
|---|---|
| `X-Signature` 公式 17/17 比对 | `samples/xsignature_verification.txt` |
| canonical 规则二分（含 query → 200 / 不含 → 403） | `dumps/full_logcat.txt` + REPORT §2.7 |
| 线上报文（23 头 + x-cp-s） | `wire_home_request.json` |
| 真机头全集 | `app_headers_live.json` |

## 2. 重打包修复生效
| 证据 | 文件 |
|---|---|
| App 自身 `home/main` → 200 / 137,642 B | `screens/probe_app_home_200.png` + `dumps/full_logcat.txt` |
| 签名时 path 已含 query（CPSIGPATH） | `dumps/full_logcat.txt` |

## 3. 翻页可用
| 证据 | 文件 |
|---|---|
| App `curPage=1..6`，失败请求 0 条 | `dumps/cpdump_pagination.txt`、`dumps/full_logcat.txt` |
| 探针用真实 nextPageKey 打 curPage=2 → 200 | `notes` 阶段十二 |

## 4. 阻塞点：id=1 端点族需要设备会话
| 证据 | 文件 |
|---|---|
| 原版包 PLP 打开但报网络错误 | `screens/genuine_app_plp_fail.png` |
| `pages/1/link-categories/*` → 403（含参数全变体） | `dumps/full_logcat.txt` |
| `endpoints/1/recommendation/feeds` → 403 | `dumps/full_logcat.txt` |
| euid 为空 + GMS integrity 失败 | `dumps/full_logcat.txt` |

## 5. 排除性对照
| 证据 | 文件 |
|---|---|
| 代理/客户端/地理/令牌/头/参数 全排除 | `proxy_ab_test.md` |
| 38 个免费 KR 代理测活（全被拒） | `kr_proxy_scan.txt` |
| 26 端点准入矩阵 | `endpoint_matrix.json` |

---

## 阶段十五（2026-11-26 12:05）新增证据

| 结论 | 证据文件 |
|---|---|
| 翻页从未被拦（旧"403"是陈旧 sid/nextPageKey 造成） | `route_matrix_v2.json`（home page1/2/9 全 200；`home page2 no sid` 也 200） |
| `/v3/intro` 下发 `sid`，并暴露 serviceInfo 全量 URI 表 | `intro_20261126.json` |
| 准入粒度 = 注册路由（同一 2333 前缀：junk→404，products→403；pages/1 home/main→200 RET0002） | `route_matrix_v2.json` |
| brand-shop 路由未登录可批量取结构化商品（分页） | `brand_products_20261126.jsonl`（140 卡）、`brandshop_nike_page1.json` |
| 首页 feed 深层页含商品卡（travel widget） | `home_feed_cards_20261126.jsonl`（49 卡） |
| 匿名 intro 不下发 `x-coupang-euid` | 见 `DISCOVERY-20261126.md` §5（主机侧响应头全量） |
