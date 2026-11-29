#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# rebuild_pristine.sh —— 资源零改动重打包（官方资源原样保留，只注入 DEX/清单）
#
# 为什么需要它：
#   旧流程 `apktool b full_dec` 会从 apktool 的*文本解码*重新编译全部资源。
#   apktool 解码时无法解析只存在于 split 包里的资源 ID（如 0x7f080579），
#   会把它写成 @null；aapt2 再编译就固化成了 0x00000000。
#   结果：912 个 XML 的外部引用被打空（selector/layer-list/动画/布局），
#   任何触及这些资源的 View 在 inflate 时抛异常 → App 崩溃 → ErrorLandingActivity。
#
#   本脚本改为：以官方 base.apk 为壳，只替换
#     1) classes*.dex        —— 我们打过补丁的 smali 产物
#     2) AndroidManifest.xml —— 需要注册 3 个探针 receiver
#     3) res/xml/network_security_config.xml —— 需要信任 user CA（mitm）
#   其余 res/、resources.arsc、assets/、lib/ 全部逐字节保持官方原样。
#
# 用法：
#   bash tools/rebuild_pristine.sh [OUT_APK]
# 环境：
#   ANDROID_SDK_ROOT  （默认 /opt/homebrew/share/android-commandlinetools）
#   KS                 （默认 builds/probe.keystore，口令 android / alias probe）
# ---------------------------------------------------------------------------
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-/opt/homebrew/share/android-commandlinetools}"
BT="$ANDROID_SDK_ROOT/build-tools/34.0.0"
AAPT2="$BT/aapt2"; ZIPALIGN="$BT/zipalign"; APKSIGNER="$BT/apksigner"

OFFICIAL="$ROOT/samples/base.apk"
BUILD_DIR="$ROOT/workspace/full_dec/build/apk"
NSC_SRC="$ROOT/builds/probe_signed28.apk"   # 内含已编译好的 patched nsc
KS="${KS:-$ROOT/builds/probe.keystore}"
OUT="${1:-$ROOT/builds/probe_pristine.apk}"

WORK="$(mktemp -d /tmp/cp_pristine.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT

echo "== [1/7] 解出官方 base.apk 全部条目 =="
mkdir -p "$WORK/pkg"
( cd "$WORK/pkg" && unzip -qq "$OFFICIAL" )

echo "== [2/7] 移除官方签名与既有 dex =="
rm -rf "$WORK/pkg/META-INF"
rm -f "$WORK/pkg"/classes*.dex

echo "== [3/7] 注入补丁 DEX（来自 apktool 构建产物）=="
cp "$BUILD_DIR"/classes*.dex "$WORK/pkg/"
echo "    dex 数量: $(ls "$WORK/pkg"/classes*.dex | wc -l | tr -d ' ')"

echo "== [4/7] 注入补丁 AndroidManifest.xml（含 3 个探针 receiver）=="
cp "$BUILD_DIR/AndroidManifest.xml" "$WORK/pkg/AndroidManifest.xml"

echo "== [5/7] 注入 patched network_security_config（取自已验证编译产物）=="
( cd "$WORK" && unzip -qq -o "$NSC_SRC" "res/xml/network_security_config.xml" -d nsc )
cp "$WORK/nsc/res/xml/network_security_config.xml" "$WORK/pkg/res/xml/network_security_config.xml"

echo "== [6/7] 打包 + 对齐 =="
( cd "$WORK/pkg" && zip -q -r -X "$WORK/unsigned.apk" . -x '.DS_Store' )
"$ZIPALIGN" -p -f 4 "$WORK/unsigned.apk" "$WORK/aligned.apk"

echo "== [7/7] 签名 =="
"$APKSIGNER" sign \
  --ks "$KS" --ks-pass pass:android --key-pass pass:android --ks-key-alias probe \
  --out "$OUT" "$WORK/aligned.apk"
"$APKSIGNER" verify "$OUT" >/dev/null && echo "    签名校验通过"

echo
echo "产物: $OUT  ($(du -h "$OUT" | cut -f1))"
echo "自检: bash tools/verify_resources.sh \"$OUT\""
