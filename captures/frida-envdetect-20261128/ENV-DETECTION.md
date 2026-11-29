# Coupang 客户端环境检测实测（Frida native hook）

> 采集 2026-11-28 · com.coupang.mobile 9.5.1 · 模拟器(ranchu/arm64, Magisk+Zygisk+PIF+TrickyStore)
> 方法：frida-server 17.27.5(root) spawn 附加，hook `__system_property_get/_find` + `openat/open/access/stat/fopen`，捕获启动期
> 执行者线索：日志标签 **`DeviceSecuritySdk`**（`log.tag.DeviceSecuritySdk` / `persist.log.tag.DeviceSecuritySdk` 被查询）——Coupang 侧 RASP/设备安全 SDK

## 一句话
调用高价值接口前，`DeviceSecuritySdk` 在**本进程**跑一轮 RASP 扫描：模拟器指纹 + root 检测 + hook 框架检测 + SIM/运营商核对。**本模拟器在多个维度裸奔**（`ro.boot.qemu`、`model=sdk_gphone64_arm64`、`/dev/qemu_pipe`）。这是独立于 Play Integrity(L6) 的 **L7 客户端层**。

---

## 1. 模拟器检测
| 信号 | 实测 | 本机是否暴露 |
|---|---|---|
| `ro.boot.qemu` 属性查询 | FIND + 读到 `ro.boot.qemu.gltransport.*` | ❌ **暴露**（qemu 属性存在） |
| `ro.product.model` | 读到 `sdk_gphone64_arm64` | ❌ **暴露**（型号即写明 SDK 模拟器） |
| QEMU 管道 | 探 `/dev/qemu_pipe`、`/socket/qemu_pipe`、`/dev/socket/qemud` | ❌ **暴露**（goldfish/ranchu 节点存在） |
| `/proc/cpuinfo` | 读 7 次（CPU 签名核对） | ⚠️ 可能暴露 |
| VirtualBox/Genymotion | 探 `vboxvideo.ko`/`vboxsf.ko`/`vboxguest.ko`、`/dev/vbox*`、`/sys/module/vbox*`、`init.vbox86.rc`、`mount.vboxsf`、`/dev/socket/genyd`、`baseband_genyd` | ✅ 不命中（我们非 vbox 系） |
| BlueStacks/Nox | 探 `bluestacksHome.apk`、`/data/data/com.bluestacks.*`、`/data/bluestacks.prop`、`/system/bin/nox-prop` | ✅ 不命中 |

## 2. Root 检测（穷举 su/SuperSU 全路径）
探测所有已知路径的 `su` / `supersu` / `Superuser.apk` / `SuperSu.apk`：
`/system/bin`、`/system/xbin`、`/sbin`、`/vendor/bin`、`/vendor/xbin`、`/system_ext/bin`、`/su/bin`、`/product/bin`、`/odm/bin`、`/system/bin/failsafe`、`/data/local(/bin|/xbin)`、`/system/sd/xbin`、**`/apex/com.android.art/bin/su`、`/apex/com.android.runtime/bin/su`**（新 apex 路径也查）。
→ Magisk 若未对该 SDK 隐藏，`su` 存在即 ❌ 暴露。

## 3. Hook/注入框架检测（反 Xposed / 反 Frida）
| 探测 | 次数 | 用途 |
|---|---|---|
| `/proc/self/maps` | **22 次** | 扫自身内存映射找注入的 so（frida-agent/xposed/magisk 签名）——**能看出我们挂了 frida** |
| `/proc/net/tcp` / `tcp6` | 各 4 次 | 扫连接/端口（frida-server 默认 27042、代理、调试器） |
| `/system/framework/XposedBridge.jar` | 2 次 | Xposed 检测 |

## 4. SIM / 运营商 / 基带
查询 `gsm.operator.alpha/numeric`、`gsm.sim.operator.alpha/numeric/iso-country`、`gsm.version.baseband`、`persist.radio.multisim.config`
→ 模拟器无真实 SIM；KR 市场预期韩国运营商。❌ 可能暴露。

---

## 关键判断
- 这些是 **L7 客户端自读**，与 **L6 Play Integrity（DroidGuard 进程内、服务端验签）正交**。
- 本模拟器在 L7 清晰暴露：`ro.boot.qemu` + `sdk_gphone64_arm64` + qemu 管道 + `/proc/self/maps` 可见 frida。
- 但研究已证：单纯伪装型号（S1）仍 403 ⇒ **L7 不是唯一门，真正封顶的是 L6 服务端 verdict**。L7 是叠加信号，与 Google 登录墙、Coupang `/v3/*` 403 同源指向"这不是出厂真机"。
- `DeviceSecuritySdk` 是可深挖的静态逆向目标（定位其类/so，看采集结果发往哪个头/端点）。

---

# L6：DroidGuard（Play Integrity）证据采集面 — 实测

> 方法：frida 附加 `com.google.android.gms.unstable`（DroidGuard 进程），SPIC 触发 Play Integrity 请求时捕获。原始见 `dg2.log`。
> 与 L7 对比：DeviceSecuritySdk 靠**文件路径扫描**（粗、可伪装）；DroidGuard 读**验证启动链 + init 服务**（细、硬件背书）。

## DroidGuard 查询的属性（按类别）
| 类别 | 属性 | 本机实测值 | 判定 |
|---|---|---|---|
| **验证启动链(硬件证明核心)** | `ro.boot.verifiedbootstate` | **空**（真机=green） | ❌ 致命 |
| | `ro.boot.vbmeta.device_state` | **空**（真机=locked） | ❌ 致命 |
| | `ro.boot.flash.locked` | **空**（真机=1） | ❌ 致命 |
| | `ro.boot.vbmeta.digest` | 有值 | — |
| | `ro.secure` / `ro.debuggable` | `1` / `0` | ✅（PIF 伪装到位） |
| **模拟器 init 服务** | `init.svc.qemud`/`goldfish-setup`/`goldfish-logcat` | 空（Magisk/镜像隐藏） | ✅ 未命中 |
| | `init.svc.droid4x`/`noxd`/`microvirtd`/`vbox86-setup`/`ttVM_x86-setup` | 空 | ✅ |
| **Magisk 服务** | `init.svc.magisk_service`/`magisk_pfs`/`magisk_pfsd` | 空（Magisk 改名隐藏） | ✅ 未命中 |
| **adb/调试暴露** | `init.svc.adbd` | **running** | ⚠️ |
| | `sys.usb.config` | **adb** | ⚠️ |
| | `service.adb.root`/`tcp.port`/`tls.port` | 空 | ✅ |
| **设备身份** | `ro.build.fingerprint` | **`google/sdk_gphone64_arm64/emu64a:...`** | ❌ 原始值即模拟器 |
| | `ro.product.first_api_level`/`security_patch`/`ro.hardware.egl` | — | — |
| **摄像头** | `qemu.sf.fake_camera` | 空 | ✅ |

## L6 结论
- **致命硬伤：`verifiedbootstate`/`device_state`/`flash.locked` 全空**。真机出厂锁定报 green/locked/1；模拟器无此。即使 resetprop 伪装这三个属性，**硬件 Key Attestation（TEE 签名）无法伪造对应的 RootOfTrust**，Google 服务端交叉验签即揭穿。
- `fingerprint` 原始值仍是模拟器（PIF 只在 GMS 视图内改）。
- ∴ DroidGuard 采集的证据无法支撑 STRONG，与 `/v3/*` 403、Google 登录墙同源。

---

# Direction 1：DeviceSecuritySdk 静态定位 — 实测

> APK：base.apk(dex) + split_config.arm64_v8a.apk(so)

## 调用链（已坐实）
```
com.coupang.mobile.device.security.sdk.DeviceSecuritySdk   (Java, classes.dex)
      │  System.loadLibrary("cdssdk")
      ▼
lib/arm64-v8a/libcdssdk.so   (native, 字符串加密/混淆 = 商业 RASP；跑我们 hook 到的 qemu/su/maps/vbox 检测)
      │  检测结果
      ▼
com.coupang.mobile.signature.DeviceSecurityManager   ← 在 signature 包
      │  与 x-cp-s / X-Signature 同在 classes2.dex（DeviceSecurityManager×7, x-cp-s×2 共存）
      ▼
请求头 x-cp-s / X-Signature（设备安全结果随签名上行）
```

## 要点
- **`libcdssdk.so` = Coupang Device Security SDK 原生后端**，字符串全加密（`strings` 仅剩编译器 banner），检测逻辑运行时解密——这就是 L7 那堆 su/vbox/qemu 路径扫描的来源。
- DeviceSecuritySdk 的输出经 `DeviceSecurityManager`（**signature 包**）并入请求签名；二者与 `x-cp-s`/`X-Signature` 同 dex，**证实设备风控信号搭签名通道上行**，而非独立端点。
- classes.dex 内含完整 `/v3/*` 路由表（含 `categoriesHome:/v3/categories/home` —— 即 403 那条）。
- 深挖下一步（需反编译 REA/jadx）：DeviceSecurityManager 的具体方法 → x-cp-s 字段级映射。

---

# 深挖：libcdssdk.so native 方法逆向 + x-cp-s 构造（运行时实测）

> 方法：frida hook `art::JNI::RegisterNatives` 抓 cdssdk 动态注册的 native 表（导出仅 `JNI_OnLoad`，natives 全动态注册、名字混淆成单双字母），再用 JNIEnv 函数表直读 jstring 解码每个方法的输入/输出。原始见 `cdssdk-natives.txt`。

## native 方法表（角色由运行时 I/O 解出）
| native | 签名 | 实测角色 |
|---|---|---|
| **`GS`** | `(String, String, long, bool, String)→String` | **x-cp-s 签名生成器**。入参=①14段 canonical `GET\|host\|path\|COUPANG\|Android\|14\|9.5.1\|…\|<fcm>` ②`c1..c4` 载荷 ③时间戳 ④算法版本 `1.1.0`；返回=完整 x-cp-s 值 |
| **`E`** | `(ctx, JSON)→String` | **环境指纹采集+加密**。入参 JSON = `{"lid":"AAGi…","ts":…,"info":{"platform":"android","model":"sdk_gphone64_arm64",…}}` → 加密 blob = c4 |
| `SI`/`SI2`/`L`/`L2` | `(ctx, lid)→String` | **设备 ECDH 密钥**：返回 EC P-256 公钥 SPKI(`MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE…`) = c7，附密钥 blob |
| `CR` | `(ctx, 5500字节blob)→String` | 校验/控制，返回 `suppress`（反篡改 verdict?） |
| `RL` | `(String×3)→void` | 上报/日志 |
| `SD`/`SDD`/`SS6CR`/`S5UDF` | `(int…)→void` | 配置/setter |

## x-cp-s 构造链（坐实）
```
E(deviceInfo{model:"sdk_gphone64_arm64", lid, ts, …}) ──加密──► c4
SI2/L2(lid) ──► c7 = EC P-256 公钥(SPKI)
GS(canonical14, "c1=1&c2=1.0.1&c3=<ts>&c4=<c4>", ts, true, "1.1.0")
      │  （每个 cmapi 请求调用一次——/modular、/v3/intro、/v3/ablist…全走）
      ▼
x-cp-s = base64( c1=1 & c2=1.0.1 & c3=<ts毫秒> & c4=<加密环境指纹> &
                 c5=com.coupang.mobile & c6=9.5.1 & c7=<EC-P256公钥> & c8=<滚动id/签名> )
```

## 对渗透目标的关键含义
- **模拟器身份被打进 x-cp-s**：`E` 的输入 JSON 里 `model=sdk_gphone64_arm64` 明文，被加密成 **c4** 随每个请求上行。要伪装须 hook `E` 的输入 JSON（或其数据源），而非仅改系统属性。
- 但 `E` 的加密是**对称/设备密钥**，服务端能解；且 Coupang 服务端**交叉比对 L6 Play Integrity**（独立、不可伪造）。∴ 研究既有结论成立——**单改型号仍 403**，因为 x-cp-s 可伪装的那半边与 L6 硬件证明对不上。
- `GS/E/SI2` 均在 `libcdssdk.so`，字符串加密；但**算法版本 `1.1.0`、c1..c8 字段、14段 canonical 顺序**已全部实测取得，与 REPORT.md §2 的 x-cp-s 描述吻合并补全。

---

# 受控实验：篡改 x-cp-s 里的 model，/v3/categories/home 是否仍 403

> 方法：frida hook `E(ctx, JSON)`，onEnter 用 `NewStringUTF` 把输入设备信息 JSON 的 `model` 字段替换后再放回，使 c4 携带伪装机型；E 随后用真机密钥重加密、GS 重签名 → x-cp-s 仍密码学有效。再触发类目请求看返回码。

## 过程（实测）
```
E-ORIG    {"lid":"AAGi…","ts":…,"info":{"platform":"android","model":"sdk_gphone64_arm64",
           "app":"com.coupang.mobile","appVersion":"9.5.1",
           "sdk":"device-security-sdk-android","sdkVersion":"1.3.0.202609101130"}}
E-SPOOFED {…,"model":"SM-S918N",…}      ← 三星 S23 Ultra 型号
→ 触发 /v3/categories/home
→ Volley: Unexpected response code 403  （重试两次均 403）
```
> 注：该 SDK 的 env JSON 仅携带 `model`（无 fingerprint/manufacturer/brand），故 model 即其设备标识字段。替换仅改明文、不破坏签名——403 是**真·verdict 驱动**，非签名校验失败。

## 结论（A/B 坐实）
除 x-cp-s 中的 model 外全相同 → **结果不变，仍 403**。证明：
- **客户端在 x-cp-s(c4) 里声明的机型不是门禁**；伪装它无效。
- 门禁是 **L6 Play Integrity STRONG（服务端、不可伪造）**，独立于 x-cp-s。
- 与 STAGE25 的 `/v3/categories/home` 403、S1-MODELSPOOF 的"改型号仍 403"**三方互证**：x-cp-s 这条软件通道可伪装的那半边，与 L6 硬件证明对不上，服务端以 L6 为准。

> 边界：本实验只证"x-cp-s 的 model 通道非门禁"，未证"model 在所有通道都无关"（Play Integrity 令牌内含真设备证据，那条不可改）。

---

# 追加验证：三条设备证明通道的真实归属（Java bridge 实测）

> 方法：frida-compile + frida-java-bridge，hook `setAttestationChallenge`（谁做 Key Attestation）、`KeyStore.getCertificateChain`、Play Integrity 类、及 Coupang 自有 attestation 类。spawn Coupang + 触发类目。

## 实测谁在做什么
| 通道 | 谁在调用（实测调用栈/类） | 证据 |
|---|---|---|
| **B. Keystore Key Attestation** | **Incognia**（`com.incognia.internal.*` 调 `setAttestationChallenge`；证书别名 `icg-…`） | 挑战=UUID `f9007108-…`；读回 **5 条证书链**（TEESimulator 用 keybox 7b1b… 伪造）；`TEESimulator: Using EC keybox` 日志印证 |
| **C. Play Integrity** | **Coupang 自有** `com.coupang.mobile.business.ecommerce.initializer.PlayIntegrityAttestationProvider.a/b/c` 实测 fire | 走混淆 Play Core 类(`at/au/av`)，故公共 `IntegrityManager.*` hook=0 |
| **A. x-cp-s c4 的 model** | Coupang `DeviceSecuritySdk`/`libcdssdk.so`（见上文） | 篡改→仍 403 |
| （登录态）| `com.coupang.mobile.platform.coupanglogin.DeviceAttestationProvider` | 本次未 fire（登录门控） |

## 回答"model 和 keybox 一致能否过"——实测证伪
- **类目请求的硬件 Key Attestation(B)属于 Incognia 风控打分，不是硬门**：keybox 已在供证（`can reach STRONG`、未吊销），`/v3/categories/home` **仍 403** ⇒ B 不是封顶门。
- **Coupang 的硬门是 Play Integrity(C)**：`PlayIntegrityAttestationProvider` 实测在跑；C 是 Google 签的 verdict，**既不读 x-cp-s 的 model(A)、也不信 Incognia 的 keybox(B)**，而本机 DroidGuard 的 `verifiedbootstate` 全空 ⇒ C 到不了 STRONG。
- ∴ 把 A(E 的 model) 对齐到 B(keybox 设备) **改变不了 C 的判定**；且标准 Key Attestation 证书通常不含可对齐的 model 字段。**"两个伪造信号自洽 ≠ 真实"**，封顶门是 C 的硬件 verdict，物理不可伪造。

> 净结论：A/B/C 三通道已分别证伪/定性——A 非门（实验）、B 非硬门（keybox 供证仍 403）、**C 为唯一封顶门且不可伪造**。model 一致性不是 403 的成因。

---

# 深挖二：类目路由的门其实不在 L6，但客户端怎么改都翻不动（实测）

## 发现 A：类目请求**不触发 Play Integrity**
- hook `IntegrityManagerFactory`（公共入口）+ Play Core 实现类 `az.prepareIntegrityToken`/`StandardIntegrityToken.token`：spawn + 触发 `/v3/categories/home` 全程 **factory 从未被调用**。
- 对照：`PlayIntegrityAttestationProvider.a/b/c` 只是构造/访问 provider（字段 `a:StandardIntegrityTokenProvider` 实测 **null**，未初始化），**云项目号 `634235088713`**（"UNIFIED_FOR_POC"）。
- ∴ **类目的 403 不是 L6 Play Integrity 门**；L6 留给登录/attestation/（推测）PDP 等特定流程。类目这条路上实际 fire 的设备证明只有 **Incognia 的 Key Attestation(keybox)**。

## 发现 B：客户端侧三种伪装全部无效
| 实验 | 做法 | 结果 |
|---|---|---|
| 伪装 x-cp-s 的 model | hook `E` 改 `sdk_gphone64_arm64`→`SM-S918N` | 403 |
| 掐断 Incognia | （研究 STAGE 已测） | 403 |
| **净化 RASP** | hook libc：模拟器属性抹空/改写、`verifiedbootstate=green`、su/magisk/vbox/qemu 文件返回 -1 | **仍 403** |

## 诚实结论（客户端操纵对类目门无效）
- 类目 403 **对客户端伪装是鲁棒的**：改 model、净化 RASP 属性/文件、掐 Incognia，都不翻。
- ∴ 门在**服务端**：很可能基于(a) Incognia 硬件 attested 的设备指纹（keybox 签的，服务端据此认设备、可标记）、(b) x-cp-s 的设备密钥 c7/c8 关联的设备信誉、或(c) `/v3/intro` 建会话时累积的信号。**不是可本地伪造的那半边。**
- 边界/置信：RASP 净化可能不完全（libcdssdk 或走非 libc 通道、或经 `/proc/self/maps` 检测到 frida 本身而判 tampered），故本实验证"libc 层属性/文件伪装不足以翻门"，不能单独证"RASP 完全无关"。但叠加 model 伪装、Incognia 掐断也 403，**证据合力指向：客户端侧改不动类目门**。

## 对渗透的净判断（本轮深挖总结）
- **L6（Play Integrity）用于登录/PDP** —— 不可伪造（verifiedbootstate 空，STRONG 够不到）。
- **类目/搜索等路由的门在服务端、绑硬件 attested 设备指纹** —— 客户端 model/RASP/Incognia 伪装均无效。
- 两类门都落在"服务端验硬件真实性/设备信誉"，**纯客户端软件操纵均告失败**，与整条研究 L6 核心墙结论一致并扩展之。

---

## 原始数据
`caps.log`（L7 Coupang 进程 env 扫描）、`dg2.log`（L6 DroidGuard env 采集）、`cdssdk-natives.txt`（native 方法表 + GS/E/SI2 输入输出样本）。APK 于 scratchpad。

---

# 深挖三:读服务端拒绝原因(①)+ 强制触发真·PDP(②)实测

## ① 服务端 403 的真实拒绝体 —— 故意的通用错误
线程级关联(thread 22629):
```
CPNET REQ  /v3/categories/home
CPDUMP URL /v3/categories/home  len=97
CPDUMP     {"rand":"BFAF1358_42007577_1795877140345_118.235.83.75","rCode":"RET9999","rMessage":"시스템 오류 발생"}
Volley     403 for /v3/categories/home
```
- **拒绝体 = `{"rCode":"RET9999","rMessage":"시스템 오류 발생"(系统错误)}`**,97 字节**明文 JSON**(非加密);成功请求是 `RET0000 성공`。
- `rand = <hex8>_<num>_<ts>_<客户端出口IP>` —— 服务端追踪 token,内含我们的 KR 代理 IP。
- 关键:这是 **Coupang 应用层格式的拒绝**(带 rand/rCode),**不是 Akamai 边缘 403**——请求穿透到 Coupang 自己的网关/应用层才被拒。
- **服务端故意只给通用 RET9999,不透露真实原因**(反逆向)。"读拒绝原因"的结论:服务端不说。

## ② 真·PDP(2333)实测 —— 原生页能开,数据全 403
触发法:app **充分预热**(~22s)后发内部 scheme **`coupang://product?pId=<id>`**(商品 scheme;`coupang://detail?coupangSrl=` 是**旅行**详情,勿混)→ 成功进入原生 `com.coupang.mobile.domain.sdp.presentation.view.ProductDetailActivity`。
- PDP 发出的数据请求**全部 403 + RET9999「시스템 오류」**:
  - **2333**:`/modular/v1/endpoints/2333/sdp/v2/platform/products/{id}?...&sid=...` ← 你最初的目标接口
  - ATF 广告:`/modular/v1/pages/47/sdp-atf-ads/{id}/0?...&responseType=FLATTENED`
- UI 回调:`sdp.data.network.RequestEnqueueObservable2$Callback.onError`。
- **界面表现**:PDP 外壳打开(显示列表传来的缩略图 + 顶部导航),随即弹窗 **「네트워크 연결이 원활하지 않습니다」(网络连接不畅,请重试)** —— **客户端把 RET9999 伪装成通用"网络错误"** 给用户。

## ②的关键反转:PDP 和类目是**同一道服务端门**,且客户端根本不请求 Play Integrity
- 在**预热后真正打开 PDP** 的路径上挂 Play Integrity hook:`IntegrityManagerFactory.create*` / `prepareIntegrityToken` **从未被调用**,Play Core 实现类**连加载都没加载**。类目路径同样。
- PDP 的 2333 与类目的 /v3/categories/home 返回**完全相同的 RET9999**。
- ∴ **修正此前"类目=服务端指纹门、PDP=L6 Play Integrity 门"的分层假设**:在本模拟器上,**两者命中的是同一道统一的服务端设备/会话信任门**(统一返回通用 RET9999),**客户端在这两条读路径上压根不请求 Play Integrity 令牌**。
- (Play Integrity / Key Attestation 仍为登录/attestation 等流程接线,但对商品读路径**不执行**。)

## 整体净结论(三轮深挖收束)
1. 商品读路径(类目/搜索/PDP-2333)的门 = **统一的服务端设备/会话信任判定**,返回故意模糊的 `RET9999 시스템 오류`,客户端再包装成"网络错误"。
2. 该门**对纯客户端操纵免疫**:model 伪装、RASP 属性/文件净化、Incognia 掐断——**全部仍 403**。
3. 客户端在这些读路径上**不请求 Play Integrity**;L6/Key-Attestation 是给登录/attestation 的,不是卡商品读取的那一环。
4. 能拿到数据的真路 = **出厂锁定、Play 认证的真机**(你那台能开 PDP 的 iPhone 即属此类),或在该真机上直接抓包。模拟器这条已到物理极限。
