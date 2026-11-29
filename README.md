# `work/coupang/` —— Coupang Android 逆向工程（工作区索引）

> 目标 App：`com.coupang.mobile` 9.5.1（base 160 MB + 2 split）
> 测试设备：Xiaomi MI 8（定制 Android 15）+ Google Play 认证模拟器（Android 14，AVD `coupangplay`）
> 时间跨度：2026-11-25 → 2026-11-27（23 个阶段）
> 最后整理：2026-11-27 (UTC+8)

---

## 当前结论（一句话）

密码学层与协议层已彻底打通——签名可离线自签，首页 / 翻页 / brand-shop 路由未登录即可批量取商品，题面 9 字段中 8 个可匿名采得。
高价值路由（SDP/PDP、搜索、类目首页）被拦的**根因已坐实**：**设备硬件完整性门禁 = Play Integrity `STRONG_INTEGRITY`（Google 签 verdict）+ 硬件 Key Attestation**。
模拟器/改机拿不到 STRONG verdict → 一律 403；这是硬件信任层，纯软件不可绕。详见 `deliverables/SECURITY-MODEL-20261127.md`。

---

## 一、三分钟上手

```bash
cd /Users/test/Downloads/vmp-research-dsh/work/coupang
source /Users/test/.dsh/skills/android-reverse-engineering/scripts/env.sh

# 1) 看结论（综合文档，不必按时间翻日志）
less deliverables/SECURITY-MODEL-20261127.md   # ★ 风控维度全景 + 受保护接口研究路径
less deliverables/FINAL-STATUS.md              # 状态 / 交接 / 已排除假设 / 一键路径
less deliverables/REQUIREMENTS-COVERAGE.md     # 题面 4 任务 + 9 字段逐项覆盖
#   过程日志（每个阶段怎么来的）全部在 deliverables/stages/

# 2) 看这台设备能不能打通高价值路由
python3 deliverables/tools/device_trust.py     # 5 秒：能否过「已验证启动」
python3 deliverables/tools/pdp_once.py          # 20 秒：打一条 PDP，看 200 / 403

# 3) 未登录批量取商品（已打通，8/9 字段）
python3 deliverables/tools/collect.py 20                      # 首页 feed 20 页
python3 deliverables/tools/extract_cards.py                  # 抽商品卡
CP_SERIAL=<serial> python3 deliverables/tools/brand_shop.py "나이키" 5   # brand-shop 分页采集
```

---

## 二、目录地图

```
work/coupang/
├── README.md                  ← 本文：目录地图 + 用法 + 当前状态
├── coupang-re-report-*.tar.gz ← 可移植归档（文档 + 证据 + 工具，不含 APK）
├── deliverables/              ← ★ 交付物（见 deliverables/README.md）
│   ├── <综合文档>             ← SECURITY-MODEL / FINAL-STATUS / REPORT / API-INVENTORY …（根层 = 当前定论）
│   ├── stages/                ← 过程日志（阶段十五→二十三 + ADJUDICATION + 完整日志）
│   ├── evidence/  tools/  artifacts/  samples/
├── samples/                   ← 原始输入（未改动）：官方 coupang.apks / base.apk / 官方 split
├── builds/                    ← 我们重建的包 + 构建日志
├── workspace/                 ← 工程输入（大、可重建）：apktool 工程 / jadx 源码 / native so / emu
├── captures/                  ← 运行期抓取：mitm 会话 / 截图 / 页面 JSON / 采集数据
├── tools/                     ← 工作脚本（与 deliverables/tools/ 同源）
└── notes/                     ← 早期过程笔记 NOTES.md
```

| 目录 | 是什么 | 体积 |
|---|---|---|
| `deliverables/` | **交付物**：综合文档 + 过程日志 + 证据 + 工具 + 最新 APK | ~210 MB |
| `samples/` | **原始输入**（未改动）：官方 `coupang.apks`、`base.apk`、官方 split | 389 MB |
| `builds/` | **重建的包**：`probe_pristine30.apk` + `splits_pristine/`（★ 当前唯一应使用）/ v26–v28 已作废 / keystore / 构建日志 | 650 MB |
| `workspace/` | **工程输入（可重建）**：`full_dec/`(apktool 1.6 GB)、`jadx_out/`、`libs_all/`、`emu/` | 2.0 GB |
| `captures/` | **运行期抓取**：`caps/`（mitm 会话、截图、页面 JSON、token、采集数据）+ `evidence_misc/` | 22 MB |
| `tools/` `notes/` | 工作脚本 / 早期笔记 | <0.3 MB |

**磁盘占用**：约 3.0 GB（`workspace/full_dec` 占 1.6 GB，随时可用 `apktool d` 重建）。

---

## 三、23 个阶段留下的能力（按价值）

**已证实可用**
- 签名全还原：`X-Signature = SHA-256(X-Timestamp + PCID 尾段)`；`x-cp-s` = native ECDH+AES-GCM 令牌，canonical 14 段且 **path 必须含 query**、算法版本 `1.1.0`（补丁在 `deliverables/tools/probe-smali/`）
- 会话机制：`/v3/intro` → `sid` → 内容请求的 `cartSessionId`/`sid`（陈旧 sid 会致 403/空壳）
- 准入粒度：**注册路由级**（`method + path 模板`），不是 endpointId / pageId
- 未登录批量采商品：`/modular/v1/pages/11/products/brand-shop?brandName=` 可分页，`displayItem` 直给原价/售价/折扣/选项/评分/图/ID → 9 字段拿到 8 个
- 其他可用路由：`v3/categories/all`、`endpoints/10102`、`v3/review/bestReview`(138 KB 评论) 等

**已排除的假设（每条都有对照实验）**
参数/签名版本 · 设备身份(c4/c7/c9) · 频率与冷却 · CN/SG/KR 三出口 · Play 认证模拟器 · `COUPANG|iOS` 平台声明 · +1h 时钟偏差 · 登录态 · 数据中心 vs 住宅/移动 IP

**根因（已坐实）**
高价值路由（SDP/PLP 入口/搜索）要 Google 背书的 **Play Integrity `STRONG_INTEGRITY`** + 硬件 **Key Attestation**（`verifiedBoot`/`deviceLocked` TEE 固化真实启动态）。
模拟器只能到 `DEVICE` 级、改机被 TEE 揭穿真实"已解锁" → 一律 403；出厂锁定的 Play 认证真机天然合格 → 同 IP、未登录也 200。
完整证据链见 `deliverables/stages/ADJUDICATION-20261126.md` 与 `deliverables/stages/STAGE23-PLAYINTEGRITY-20261127.md`。

---

## 四、设备与工具链现状

| 项 | 状态 |
|---|---|
| MI 8（`9dddab12`） | 伪造锁态的 LineageOS 定制 ROM，硬件证明揭穿真实"已解锁"——**设备证明类测试在此机不可信** |
| Play 认证模拟器（`emulator-5554`，AVD `coupangplay`） | 时区 `Asia/Seoul`；可过 Play Integrity DEVICE 级，但**到不了 SDP 需要的 STRONG 级** |
| Java / jadx / apktool / build-tools | `source scripts/env.sh` 后可用（apktool 3.0.3、build-tools 34.0.0） |
| 签名 oracle | 依赖设备上的探针 App（`com.coupang.probe.RUN` 广播），用 `CP_SERIAL` 指定设备 |

模拟器快照 `coupang_v28`（已装探针、时区 Asia/Seoul、已过 onboarding）：
```bash
export ANDROID_SDK_ROOT=/opt/homebrew/share/android-commandlinetools
$ANDROID_SDK_ROOT/emulator/emulator -avd coupangplay -snapshot coupang_v28 -no-window -no-audio &   # 秒级恢复
$ANDROID_SDK_ROOT/emulator/emulator -avd coupangplay -no-snapshot -no-window -no-audio &            # 冷启动
```

---

## 五、⚠️ 使用哪个包

**只用 `builds/probe_pristine30.apk` + `builds/splits_pristine/`。**
`probe_signed26/27/28.apk` **全部作废**：`apktool b` 重建资源时 7460 个 res 条目被重写、571 个密度 split 专属资源 ID 被打成 `@null`、1511 处引用失效 → 一滚到特定卡片即 FATAL 崩溃，并把 ErrorLandingActivity 误当成"跳不过去"。

```bash
adb install-multiple -r builds/probe_pristine30.apk \
  builds/splits_pristine/split_config.arm64_v8a.apk \
  builds/splits_pristine/split_config.xxhdpi.apk

bash tools/rebuild_pristine.sh builds/probe_pristine30.apk   # 资源零改动重打包
python3 tools/res_parity.py builds/probe_pristine30.apk      # 期望 RESULT: PASS
```

> - `samples/split_config.*` 是**官方签名**，与探针包不同证书，安装须用 `builds/splits_pristine/` 下的同名文件。
> - 所有抓包/证据里的 `x-cp-s`、`Authorization` 均已过期，只用于格式与机制分析。
