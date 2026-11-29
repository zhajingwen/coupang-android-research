# 环境与复现清单（MANIFEST）

## 目标与样本
| 项 | 值 |
|---|---|
| 包名 | `com.coupang.mobile` |
| 版本 | 9.5.1（versionCode 见 base.apk） |
| 签名（原版） | `signatures=[6b2ae82e]` |
| 签名（探针） | `signatures=[1a956758]`（`probe.keystore`，alias `probe`，口令 `android`） |
| 样本构成 | base.apk + split_config.arm64_v8a + split_config.xxhdpi（XAPK 形态） |

## 测试设备
| 项 | 值 |
|---|---|
| 型号 | Xiaomi MI 8 (dipper) |
| 系统 | 定制 Android 15 (SDK 35) |
| 指纹 | `Xiaomi/dipper/dipper:8.1.0/OPM1.171019.011/V9.5.5.0.OEAMIFA:user/release-keys` ← **与 SDK 不符** |
| adb serial | `9dddab12` |
| Play Integrity | **不通过**（决定性限制，见 FINAL-STATUS §4） |

## 工具链（macOS）
| 工具 | 路径 / 版本 |
|---|---|
| apktool | `/opt/homebrew/bin/apktool`（3.x） |
| JDK | `/opt/homebrew/opt/openjdk`（`export JAVA_HOME` + PATH） |
| build-tools | `/opt/homebrew/share/android-commandlinetools/build-tools/34.0.0`（zipalign / apksigner） |
| adb | `/opt/homebrew/bin/adb` |
| jadx 产物 | `jadx_out/`、`single_pdp/` |
| apktool 工程 | `full_dec/`（1.4 GB，重打包必需） |

## 重打包 → 安装 → 观测（完整命令）
```bash
export JAVA_HOME=/opt/homebrew/opt/openjdk
export PATH=$JAVA_HOME/bin:/opt/homebrew/bin:$PATH
BT=/opt/homebrew/share/android-commandlinetools/build-tools/34.0.0

# 1) 改 smali（参考 tools/probe-smali/ 的补丁）
apktool b full_dec -o probe_base.apk
$BT/zipalign -p -f 4 probe_base.apk aligned.apk
$BT/apksigner sign --ks probe.keystore --ks-pass pass:android \
   --key-pass pass:android --ks-key-alias probe --out probe_signed.apk aligned.apk

# 2) 安装（split 必须同签名）
adb -s 9dddab12 install-multiple -r probe_signed.apk \
  split_config.arm64_v8a.apk split_config.xxhdpi.apk

# 3) 观测
adb -s 9dddab12 logcat -c
adb -s 9dddab12 logcat -s CPNET CPWIRE CPSIGPATH CPPROBE CPPCID CPBODY CPDUMP CPHTTP
```

## 设备侧调试开关（踩过的坑）
```bash
# 清代理必须用 :0 —— settings delete 不会刷新 Java 系统属性
adb shell settings put global http_proxy :0
adb shell settings get global global_http_proxy_host   # 应为 null
```

## 数据侧依赖
| 项 | 说明 |
|---|---|
| `cmapi.coupang.com` | 主 API 网关（Akamai 边缘） |
| 必需头 | `coupang-app` / `x-cp-s` / `X-Signature` / `X-Timestamp` / `x-cmg-dco` 等 16 个 |
| 设备凭据 | `c4`/`c7`（服务端 provisioning 下发，存于 App 内 GlobalConfig） |
| 设备标识 | PCID 存默认 SharedPreferences 的 `wl_pcid`；也在 `coupang-app` 第 13 字段 |
| 会话 | euid（游客/登录）；本机因 integrity 失败为空 → `id=1` 端点族 403 |
