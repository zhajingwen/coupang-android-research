# 交付物索引（Coupang Android 逆向）

> 目标：`com.coupang.mobile` 9.5.1（base 160 MB + 2 split）· 测试机 MI 8 / 定制 Android 15
> 整理：2026-11-27 (UTC+8)
> 组织原则：**本目录根层 = 当前定论（综合文档）；`stages/` = 过程日志（按阶段，含每次纠偏）。**

---

## 一句话结论

密码学层与协议层已彻底打通（签名可离线自签、首页/翻页/brand-shop 路由未登录可批量取商品，9 字段中 8 个）。
高价值路由（SDP/PDP、搜索、类目首页）被拦的**根因已坐实**：**设备硬件完整性门禁 = Play Integrity `STRONG_INTEGRITY`（Google 签 verdict）+ 硬件 Key Attestation**——模拟器/改机拿不到 STRONG verdict，一律 403。这是硬件信任层，纯软件不可绕。

---

## 先读这几份（综合文档，根层）

| # | 文件 | 内容 |
|---|---|---|
| 1 | **SECURITY-MODEL-20261127.md** | ★ **风控维度全景**：8 层纵深（Akamai→签名→会话→路由准入→设备完整性→Incognia→行为）+ 受保护接口的研究路径 |
| 2 | **FINAL-STATUS.md** | **状态与交接**：结论速览、已排除假设表、被拦路由、一键采集/换机路径 |
| 3 | **REQUIREMENTS-COVERAGE.md** | 题面 4 任务 + 9 字段逐项覆盖与自评（8/9 可匿名取） |
| 4 | **REPORT.md** | 完整技术报告：架构、签名还原（§2.7 canonical）、三层防护、端点矩阵 |

## 参考清单（根层）

| 文件 | 内容 | 大小 |
|---|---|---|
| API-INVENTORY.md | 280 endpointId + 23 pageId + 路由准入实测 | 33 KB |
| AUTH-FLOW.md | 登录 / DPoP / 会话（Tier 2） | 4 KB |
| FIELD-INVENTORY.md | 首页 / 卡片 / brand-shop / PDP 字段清单 | 8 KB |
| MANIFEST.md | 环境与复现：样本 / 设备 / 工具链 / 重打包命令 | 4 KB |
| PROXY-OPTIONS.md | 代理实测（免费 KR 全被拒 + QuantumProxies 移动代理） | 7 KB |

## 过程日志（stages/，按时间，含每次判断错误与更正）

| 文件 | 阶段要点 |
|---|---|
| DISCOVERY-20261126.md | 阶段十五：翻页「被拦」是误判 + 发现 brand-shop 匿名批量路由 + 路由级准入矩阵 |
| STAGE16-20261126.md | 真机 App 自身 PDP 也 403 ⇒ 排除参数/签名类假设 |
| STAGE17-20261126.md | Play 认证设备 + iOS 平台声明 双否证 |
| STAGE18-20261126.md | 否证「是不是手机系统问题」+ 挖出 Android 客户端缺陷 |
| STAGE19-20261126.md | 指向硬件密钥证明（Key Attestation）信任分级 |
| STAGE20-REPAIR-20261126.md | 修复重打包资源损坏的根本错误 + 干净仪器重测 |
| STAGE21-SELLER-MODEL-20261126.md | REA 拆解卖家数据模型 + 三面同 IP 对照 |
| STAGE22-LOCKSTATE-20261126.md | 补齐工具链 + 真锁态 403→200 闭环计划 |
| STAGE23-PLAYINTEGRITY-20261127.md | 韩代理通未登录首页；SDP 门禁精确到 Play Integrity STRONG；发现 Incognia |
| ADJUDICATION-20261126.md | 决定性对照实验：IP 证伪 + `setAttestationChallenge` 坐实硬件证明根因 |
| PROTOCOL-instrument-integrity.md | 仪器完整性协议（避免用损坏被测物归因服务端风控） |
| NOTES-full-log.md | 完整过程日志（88 KB，含全部判断与更正） |

---

## 数据与工具

| 目录 | 内容 |
|---|---|
| `evidence/` | 实测证据：线上报文、路由矩阵、140 张 brand-shop 商品卡、intro 响应、logcat、截图、`attestation_sdk_confirm`/`hw_attestation_onchip` 硬件证明取证 |
| `tools/` | 采集/探针脚本 + `probe-smali/` 全部 smali 补丁源码（见下表） |
| `artifacts/` | 最新探针包 `probe_signed28.apk` + 探针同签名 split + `probe.keystore` |
| `samples/` | 原始输入样本（官方包，未改动） |

### evidence/ 关键证据
| 路径 | 内容 |
|---|---|
| `wire_home_request.json` | 拦截器后的线上报文（23 头，含 x-cp-s） |
| `route_matrix_v2.json` | 30 条路由准入矩阵（含 fresh sid、路由存在性探针） |
| `brand_products_20261126.jsonl` | 140 张 brand-shop 商品卡（结构化价格/选项/评分） |
| `intro_20261126.json` | `/v3/intro` 真实响应（含 `sid`、serviceInfo URI 表） |
| `attribution-retraction.md` | 归因推翻记录：4 组否证实验 |
| `decrypted_strings.txt` | `libcdssdk.so` 运行时解密的 2287 条常量 |
| `screens/*.png` | 关键界面截图（首页 / PLP 失败 / PDP 失败 / 网页拒绝） |

### tools/ 采集脚本
| 文件 | 作用 |
|---|---|
| `hfetch.py` | 主机侧直连 cmapi：oracle 现取 `x-cp-s` + 离线算 `X-Signature` |
| `route_matrix.py` | 30 条路由准入矩阵 → `evidence/route_matrix_v2.json` |
| `collect.py` / `extract_cards.py` | 首页 feed 分页器 + 抽商品卡 |
| `brand_shop.py` | **brand-shop 采集器**（分页 + `displayItem` 结构化输出） |
| `poc_collect.py` | PoC：把 RDS 响应解析成题面 9 字段 schema |
| `qp_kr_proxy.py` / `scan_kr_proxies.sh` | 韩国代理（QuantumProxies 移动 / 免费代理测活） |
| `device_trust.py` / `pdp_once.py` | 设备可信自查 + 单条 PDP 验证 |
| `emu.py` / `emu3.py` | Unicorn 模拟器（ELF 装载 / JNI 桩 / 解密字符串表） |
| `probe-smali/` | 全部 smali 补丁源码（canonical 修 query、算法版本 1.1.0、日志/代理/dump 通道） |

> 环境变量：`CP_SERIAL`（签名 oracle 所在设备，默认 `9dddab12`）、`ADB_SERIAL`（`ui.py`）、`OUT`（`brand_shop.py` 输出路径）。

安装探针包：
```bash
adb install-multiple -r artifacts/probe_signed28.apk \
  artifacts/split_config.arm64_v8a.apk artifacts/split_config.xxhdpi.apk
```

> 早期版本 v26/v27 及 26 次构建日志在 `../builds/`；官方原始包与官方 split 在 `../samples/`。
> 体积：`deliverables/` 含 APK ~210 MB，不含 `artifacts/` 仅 ~4 MB。
