# 阶段二十四：keybox 吊销判断修正（Replay Integrity）+ 第二层「App 自读环境」暴露面坐实

> 时间：2026-11-28（UTC+8）
> 环境：**Google Play 认证模拟器**（AVD 栈：Magisk v31 + Zygisk(zygisksu) + PIF Fork v19 + TEESimulator-RS v6.0.1-282 + Replay Integrity 管理栈）
> App：`com.coupang.mobile` 9.5.1
> 承接：STAGE23（把 SDP 门禁定级到 Play Integrity `STRONG`）、PDP-RECHECK-20261127（令牌本机签不出）
> 定位：本阶段**不推翻** L6 为核心墙的结论，而是（1）**修正**「本机 keybox 被吊销」这一子判断；（2）**新增坐实**一条独立于 Play Integrity 的风控维度——App 进程自读设备环境的模拟器检测。

---

## 〇、一句话结论

**两件事：①此前「keybox 被 Google 拉黑」是误报——Replay Integrity 实时对照 Google 吊销列表确认当前 keybox 未吊销、组件级「Ready for STRONG」；但这仍只是组件就绪，不是云端实测 verdict。②即便 Play Integrity 组件齐全，App 风控 SDK 在自己进程里直接读 `ro.kernel.qemu`/`ro.hardware=ranchu`/`/dev/goldfish*` 等内核级特征——PIF/TEESimulator 完全够不着这一层，模拟器身份对 App 仍一目了然。这是一条独立于 L6 的风控维度，且在原生镜像上有不可逾越的天花板。**

---

## 一、修正：keybox 并非被吊销（Finding A）

### 1.1 新证据（Replay Integrity，专业工具，实时对照 Google 吊销列表）

对当前 keybox（`keybox2`，serial `7b1b1e61…`）的权威评估：

| 项 | 结果 |
|---|---|
| Keys | **1 of 1 usable** |
| Can reach STRONG | **Yes** ✅ |
| Revocation | **Checked against Google's status list → 未吊销** |
| Valid until | **2026-12-09** |

Home 就绪清单（跑完 Replay Integrity 的 "Set up" 后）：

| 组件 | 状态 |
|---|---|
| Key attestation | ✅ TEESimulator-RS v6.0.1-282 |
| Build spoof | ✅ Play Integrity Fork v19 |
| Zygisk | ✅ zygisksu |
| Keybox | ✅ Valid until Dec 9（can reach STRONG） |
| Per-app keys | ✅ 4 keys |
| Fingerprint | ✅ 新装（这正是之前缺的那块） |
| **总判定** | ✅ **Ready for STRONG**（每 6 小时自动刷新保活） |

### 1.2 旧判断错在哪

- STAGE 早期基于 **KeyAttestation 1.8.4** 报的 `Unknown root` 判「keybox 被拉黑/共享」——
  那是该工具**自带信任列表太旧的误报**，非 Google 实测。
- Replay Integrity 用 **Google 吊销列表**实测：这把 keybox 可用、未吊销、能到 STRONG。真正缺的只是一个有效**指纹**，"Set up" 一键补上。

### 1.3 Play Integrity 三级校准（证据校准，仍非云端实测）

| 级别 | 判断 | 依据 |
|---|---|---|
| BASIC | 极可能过 | 不需 keybox，PIF 伪装即可 |
| DEVICE | 极可能过 | PIF 已把 DroidGuard 内设备改成有效 **Pixel 8a** 指纹（产 `MEETS_DEVICE` 的标准手法）；且 Coupang 用 Play Integrity 全程无拦截运行，自洽 |
| STRONG | **组件就绪**（修正：此前判「不过」） | keybox 未吊销 + can reach STRONG + 指纹/模块齐全 |

### 1.4 ⚠️ 诚实边界（勿当「已实测过墙」）

- **「Ready for STRONG」是组件级就绪判定，不是云端实测 verdict**：对「keybox 是否吊销」这一最关键环节已用 Google 列表实测通过，但完整 verdict 文字仍需 **Cloud 项目号**才能取。
- 本地检测器均无法在**不配服务器/项目号**下给出 Google 实测判定：SPIC 的 google/server 解码都要自填服务器；1nikolas 自带服务器版只在 APKMirror（反爬难下）；模拟器无 Google 账号，Play 商店装不了检测器。
- **与 PDP-RECHECK 不矛盾**：组件就绪 ≠ 本机已签出令牌。PDP-RECHECK 所述「Phonesky 桩 / 无 Google 账号 → 令牌签不出」仍是该镜像的现实制约；组件齐全是必要非充分。

---

## 二、新增维度：第二层「App 自读环境」暴露面（Finding B）★

### 2.1 两层彻底不同

- **第一层 Play Integrity（Google 的证明）**：PIF 只在 **GMS/DroidGuard 进程内**改指纹——骗的是 Google。已组件就绪（见上）。
- **第二层 App 自身设备环境检测（风控 SDK）**：在 **App 自己进程里**直接读系统属性 / 文件节点 / 硬件特征——**PIF、TEESimulator 一个都没碰**。Play Integrity 三绿，与「App 自己看出是模拟器」是两码事。

### 2.2 实扫暴露点（任何 App 直接读即判定模拟器）

Build 属性（一眼假）：
```
ro.product.model      = sdk_gphone64_arm64
ro.product.device     = emu64a
ro.build.fingerprint  = google/sdk_gphone64_arm64/emu64a:14/UE1A...release-keys
```
致命内核特征：
```
ro.kernel.qemu = 1        ro.hardware     = ranchu
ro.boot.qemu   = 1        ro.hardware.egl = emulation
```
内核设备节点：`/dev/goldfish_address_space`、`goldfish_pipe_dprctd`、`goldfish_sync`

### 2.3 处理天花板

| 暴露层 | 能否处理 | 手段 |
|---|---|---|
| Build 属性（model/fingerprint…） | ✅ 能，干净 | `resetprop` 系统级改真 Pixel，与 PIF 对齐 |
| `ro.kernel.qemu` / `ro.hardware=ranchu` | ⚠️ 可改但有风险 | `resetprop` 可删/改，偶尔影响稳定性 |
| `/dev/goldfish*` 节点、缺传感器/SIM、CPU 特征 | ❌ 删不掉 | 只能逐 App Hook 文件访问（LSPosed + 反检测模块 Vector-LSPosed），金融级风控仍不保证隐身 |

**核心实话**：这是一台 **QEMU(ranchu)** 模拟器，内核级痕迹无法在原生镜像上彻底抹掉。
属性伪装 + LSPosed Hook 能过大多数检测，但遇到够狠的风控（尤其**支付环节**）仍可能被识破——这是模拟器反检测的固有极限，不是配置问题。

### 2.4 对 PDP 门禁的意义

- 这是一条**独立于 L6 Play Integrity 的风控维度**（App 自读环境），应在风控模型里单列。
- 即便把 L6 组件补到 Ready for STRONG，L7 这一层（App 进程直读 goldfish/qemu 特征）在模拟器上依旧暴露 → 对「用模拟器匿名打开 SDP」构成又一道墙。
- 务实下一步（降低盲目堆反检测）：**先走一遍真实流程**（登录/进需风控功能），看 Coupang 到底卡不卡这层、卡在哪、报什么，再决定投入深度（resetprop 属性伪装 vs. LSPosed+Vector 逐 App Hook）。

---

## 三、交叉引用与对既有文档的影响

- 修正点已同步到 `SECURITY-MODEL-20261127.md`（L6b keybox 吊销表述 + 新增「App 自读环境」子维度）。
- 不改动 L6 为核心墙的总结论；STAGE23 / ADJUDICATION 对真机侧 `setAttestationChallenge` 的坐实不受影响。
- 备份：当前 keybox 与 tricky_store 配置已备份至设备 `/data/local/tmp/ts_backup`（可恢复）。
