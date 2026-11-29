# 阶段二十二：补齐工具链 + 真锁态 403→200 闭环

> 时间：2026-11-26 20:10 起（UTC+8）
> 设备：Xiaomi MI 8 / `dipper` / adb `9dddab12`（此前为 LineageOS 15 + 软件伪造锁态）
> 触发：上一轮遗留的两个"环境缺口"——①无 JDK/aapt2/apksigner 编不出也签不了探针 APK；
> ②REA 侧无 Ghidra/Hopper/IDA/Kuna 反汇编不了 `.so`。本轮把这两条补齐，并执行
> "**把设备换成真锁态 → 403 变 200**"的行为闭环。

---

## 一、环境缺口：复核结果与补齐方式

### 1.1 编译/签名链路 —— 缺口已消除（此前判断有误）

| 项 | 上一轮判断 | 本轮实测 |
|---|---|---|
| JDK | `/usr/bin/java` 是空壳 → 无 JDK | **Homebrew openjdk 27.0.1.1 已装**（keg-only，未进 PATH）：`/opt/homebrew/opt/openjdk/libexec/openjdk.jdk/Contents/Home` |
| aapt2 | 无 | `~/Library/Android/sdk/build-tools/35.0.0/aapt2`（2.19-11948202） |
| apksigner | 无 | 同目录 `apksigner`（依赖上面那个 JDK） |
| d8 / zipalign | 无 | 同目录 |
| platform | 无 | `platforms/android-35/android.jar` |

⇒ 不是"没装"，是 **JDK keg-only + 未设 `JAVA_HOME`** 导致整条链看起来不可用。

**固化**：新增 `tools/env.sh`（`source` 后自动导出 `JAVA_HOME` / `BT` / `PLATFORM` / `PATH`），
`bash /Users/test/.dsh/skills/android-reverse-engineering/scripts/check-deps.sh` 现在报
**Required dependencies OK**（此前 `INSTALL_REQUIRED:java`）。

**实证**（不是"应该能编"）：本轮用 `aapt2 link → javac → d8 → zipalign → apksigner`
从零构建并签名了 TEE 证明探针 `builds/attprobe.apk`，证书 SHA-1 `9acde4bc3ebbe54f…`
（与 `builds/probe.keystore` 一致），安装即用：

```
bash tools/build_attprobe.sh          # 源码 tools/attprobe/
```

### 1.2 静态反汇编 —— 缺口已消除（REA 自带 Ghidra）

`binary_session` 显示分析 provider 绑定 **Ghidra 12.1.4**
（`~/.dsh/plugins/rea-bundle/vendor/ghidra`，自带 Temurin JDK 21，AARCH64 反编译器就位）。
不是"一个都没装"，而是此前没调用。本轮已实际对 `libcdssdk.so` 做了静态分析（见 §二）。

---

## 二、`libcdssdk.so`：从"字符串清单"升级为"协议级证据"

sha256 `2f11e56fd8ff262ffa2fc06e282730ce19561bc79b8a3115d0804510dcf1628f`（arm64-v8a，3.87 MB）

### 2.1 静态事实

| 观测 | 值 | 意义 |
|---|---|---|
| 导出符号 | **仅 1 个**：`JNI_OnLoad` @ `0x236d30`（Ghidra 重定位后） | 全部功能走 `RegisterNatives` 动态注册，符号表被剥 |
| Ghidra 识别函数 | 2231 | 代码量大、控制流平坦化（`JNI_OnLoad` 只剩 1 个基本块 + 无法还原的跳转表） |
| Ghidra 定义字符串 | 217 | 且**不含** `Attestation` / `verifiedboot` / `StrongBox` / `KeyAttestation` |
| `NEEDED` | libandroid / libmediandk / libdl / liblog / libm / libc | **无 libssl、无 libcurl** |
| 网络类导入 | 仅 `inet_ntop`（本地网卡枚举） | **该 .so 自己不发网络请求** |

⇒ 两条推论：
1. 上一轮用 Unicorn 解出的 2286 条常量（含 `setAttestationChallenge`、`CN=App Attest Key`、
   `KeyAttestation_default/strongbox`、`ro.boot.verifiedbootstate`）在**静态字符串表里不存在**
   —— 证实是运行时解密串，也解释了为什么静态搜不到。
2. 设备完整性载荷由 native **本地生成**，再由 **Java 层**上传；不是 native 自己外联。

### 2.2 Java 侧 JNI 面（jadx）

`p023c/c/m/d/s/s/J.java`（唯一 `System.loadLibrary("cdssdk")` 处）暴露：

```
AFC / CR / E / FP / L / L2 / LE / R / SI / SI2   (Context,String) -> String   采集/装配
GS(String,String,long,boolean,String) -> String                                生成 x-cp-s 签名
RL / SD / SDD / SS6CR / S5UDF                                                   日志与开关
```

### 2.3 协议链（`com.coupang.mobile.device.security.sdk.DeviceSecuritySdk`）

| 步骤 | 端点 | 请求体 | 实测 |
|---|---|---|---|
| 1 取配置 | `POST /modular/v1/endpoints/12953/m/c` | `J.E(ctx, {lid,ts,info{platform,model,app,appVersion,sdk,sdkVersion}})` | **200**，响应 5630 B（gzip 4325 B） |
| 2 上报设备档案 | `POST /modular/v1/endpoints/12952/m/r` | `J.FP(ctx, filesDir)` | **200**，请求 **16333 B**，响应 **182 B**（token） |
| 3 错误上报 | `POST /modular/v1/endpoints/12955/m/er` | `J.LE(ctx,null)` | **200**，请求 13934 B |
| 兜底 | 同上 12952 | `J.FP`（先 `J.AFC` 以 `0|` 开头为前置条件） | — |
| Lite 初始化 | 无网络 | `J.L / J.L2(ctx, lid)` → 返回 `id|token` 两段 | — |

调用方：`com.coupang.mobile.signature.DeviceSecurityManager`（jadx10 可见内部类，主类反编译失败，
按方法级证据记）。

**关键量化事实**：`12952` 的请求体 **16.3 KB**。设备档案（不含大图/大文本）到 16 KB 量级，
与"4 层 TEE 证明证书链 + 几百项检测结果"一致；服务端回 **182 B token** ——
说明**服务端确实收到了设备完整性材料**，并把它折算成一个 token。

> 这三个端点全部 **200**，即"上报通道"是通的；被拒的是内容判定，不是通道。

---

## 三、本机硬件证明：基线（A）

自建探针 `builds/attprobe.apk`（`setAttestationChallenge` + 手写 DER 解析 KeyDescription）：

```
attestationVersion      = 2
attestationSecurityLevel= 1 (TrustedEnvironment/TEE)      ← 硬件签发
keymasterSecurityLevel  = 1 (TEE)
attestationChallenge    = "stage22-pre_lineageos_unlocked-1795695728"   ← 本轮新 nonce，非回放
teeEnforced.RootOfTrust:
  verifiedBootKey   = D5A45BFFE65EF500725B4BC16E60BA39910D364324F702BE75ED825C1C78A50C
  deviceLocked      = false        ← 真实：未锁
  verifiedBootState = 2 (Unverified/orange)
```

对照 getprop（同一时刻）：`ro.boot.flash.locked=1`、`ro.boot.verifiedbootstate=green`、`debuggable=0`
——**软件属性伪造，TEE 证明戳穿**（与上一轮结论一致，本轮用自建工具独立复现）。

同机同刻 SDP 实测（`tools/pdp_once.py`，经 App 自身 OkHttp）：

```
endpoints/2333/sdp/v2/platform/products/9787204758
STATUS 403  {"rand":"DF094A5E_..._109.61.127.216","rCode":"RET9999","rMessage":"시스템 오류 발생"}
```

⇒ **基线 A = 未锁真机 + 403**。

---

## 四、闭环实验设计（单变量）

上一轮的对照都有混杂（换 IP、换 ROM、换包）。本轮改成**同一台机、同一 ROM、同一 IP、
同一 App、同一 lid**，只改 bootloader 锁态：

| 步骤 | 动作 | 期望 TEE | 期望 SDP |
|---|---|---|---|
| 0 | 刷官方 `dipper_global_images_V12.0.3.0.QEAMIXM`（**不锁**，`flash_all.sh`） | deviceLocked=false / state=2 | 待测 |
| 1 | 开 USB 调试 → 装 attprobe + 探针 App | 同上 | **A′：预期 403** |
| 2 | `fastboot oem lock`（不擦数据，lid 不变）→ 重启 | **deviceLocked=true / state=0 Verified(green)** | **B′：预期 200** |

判定：
- B′ 的 TEE 三件套翻成 `true / 0 / green` **且** SDP 200 → 硬件证明分档成立，403→200 闭环完成；
- TEE 翻了但 SDP 仍 403 → 排除硬件证明，门槛另在（登录态 / 参数 / 服务端画像）；
- 两者都没翻 → 刷机步骤本身失败，需回到步骤 0。

工具：`tools/relock.sh {check|flash|lock|unlock}`、`tools/verify_trust.sh <serial> <tag>`。

---

## 五、风险与不可逆性（如实记录）

1. **刷机擦数据**：`flash_all.sh` 会重建 `/data`，设备上的 App/账号/配置全丢；
   脚本含 `fastboot flash userdata`。
2. **重上锁不可轻易回退**：小米设备 `fastboot oem unlock` 裸命令通常失败，需 Mi Unlock 工具 +
   账号绑定（部分情况有等待期）。**锁上之后很难再刷回 LineageOS**。
3. **回刷固件有 ARB（anti-rollback）风险**：官方脚本里的 ARB 检查是**注释掉的**，
   需要人工 `fastboot getvar anti` 比对。xbl/abl 在脚本靠前位置先刷，被拒时尚未动 system/userdata。
4. **首启需人工**：擦数据后 adb 未授权、USB 调试默认关闭，setup wizard 需人工过一遍
   （语言 / Wi-Fi / 跳过帐号），再开开发者选项 + USB 调试 + 授权本机 RSA。
   这一步无法自动化（adb 授权依赖 /data 与屏幕交互）。

---

（结果见 §六 / §七，随执行追加）
