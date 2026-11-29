# 归因推翻记录（阶段十四，2026-11-26 11:10–11:15）

先前结论「403 = 设备 Play Integrity 失败 → 无 euid 会话」**已被实验推翻**。
本文保存四组否证实验的原始结果。

## 实验 1：App 启动期是否建立会话
```
$ adb shell logcat -c; am force-stop; monkey -p com.coupang.mobile …
$ adb shell logcat -d -s CPWIRE | grep -oE 'WIRE (GET|POST) [^ |]+'
GET  cmapi.coupang.com/modular/v1/endpoints/112234/variable-templates?…
GET  cmapi.coupang.com/modular/v1/pages/32/home/main?requestType=prefetch
GET  cmapi.coupang.com/v3/intro?isSimpleCategory=true&executeType=N&sid=058a…
POST cmapi.coupang.com/v3/ablist
POST cmapi.coupang.com/modular/v1/pages/53/ad-info
GET  entrance.coupang.com/api/v1/markets
POST cmapi.coupang.com/v3/abtest/tracking

$ … | grep -icE 'auth|token|session|login'
0
```
⇒ **匿名用户不建立任何会话**；`coupang-app` 里 euid 为空是正常状态。

## 实验 2：手工补 euid / 改 view-name
目标：`/modular/v1/pages/1/link-categories/components/208725?…`
（canonical 随头一起重签）

| 变体 | 结果 |
|---|---|
| baseline | 403 / 112 B |
| `x-coupang-euid: `（空） | 403 / 112 B |
| `x-coupang-euid: 1` | 403 / 112 B |
| `x-view-name: /plp` | 403 / 112 B |

## 实验 3：伪造客户端版本（canonical 同步重签）
| 版本 | 结果 |
|---|---|
| 9.5.1（实际） | 403 / 112 B |
| 9.9.9 | 403 / 112 B |
| 10.0.0 | 403 / 112 B |
| 10.5.0 | 403 / 112 B |
| 11.0.0 | 403 / 112 B |

## 实验 4：加 Authorization（判断是否"缺令牌"）
目标：`/modular/v1/endpoints/2333/sdp/v2/platform/products/35671790?sid=…`
| 变体 | 结果 |
|---|---|
| 无 Authorization | 403 / 112 B `rand` |
| `Authorization: Bearer dummy` | 403 / 112 B `rand` |

⇒ 网关在鉴权之前就拒绝，**不是缺令牌**。

## 补充：两层判定确实不同
| 请求 | 响应 | 层 |
|---|---|---|
| `/modular/v1/endpoints/2333/…`（PDP） | **403** `{"rand":…}` | 网关准入 |
| `/v3/products/35671790`（GET/Accept/POST 三种） | **401** `{"rCode":"RET9999"}` | 业务鉴权 |
| `/v3/products/{id}/vendor-items/{vid}` | 404 `RET0400 invalid URL` | 路由 |

## 结论
- **已证实**：同一时刻、同一套头、同一 token，`home/main` 200 而 `2333/PLP/search` 403 ⇒ **端点级准入**，与签名、IP、版本、参数、重打包无关；正版包同样被挡。
- **未证实**：该准入的依据（设备画像？账号？其他维度？）。
- **因此撤回**"必须换机器"的结论；下一步候选（都不需要新硬件）：
  1. 本机登录账号后重测（身份变化最可能翻转）
  2. 本机跑 Play 认证模拟器作对照
  3. 从 iPhone 抓一次成功请求做样本对比
