#!/usr/bin/env bash
# build_attprobe.sh — 用 aapt2 + javac + d8 + zipalign + apksigner 编译并签名 TEE 证明探针。
# 依赖： tools/env.sh （JDK + build-tools 35.0.0 + platform android-35）
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WS="$(cd "$HERE/.." && pwd)"
source "$WS/tools/env.sh"

PROJ="$HERE/attprobe"
OUT="${1:-$WS/builds/attprobe.apk}"
KS="$WS/builds/probe.keystore"
WORK="$(mktemp -d)"
echo "work=$WORK"

# 1) resources  (none) + manifest -> unsigned apk skeleton
"$BT/aapt2" link \
  -o "$WORK/base.apk" \
  -I "$PLATFORM" \
  --manifest "$PROJ/AndroidManifest.xml" \
  --min-sdk-version 24 --target-sdk-version 35 \
  --auto-add-overlay

# 2) javac -> classes
mkdir -p "$WORK/classes"
javac --release 11 -nowarn \
  -classpath "$PLATFORM" \
  -d "$WORK/classes" \
  $(find "$PROJ/src" -name '*.java')

# 3) d8 -> classes.dex
"$BT/d8" --release --min-api 24 --lib "$PLATFORM" \
  --output "$WORK" \
  $(find "$WORK/classes" -name '*.class')

# 4) pack dex into apk
( cd "$WORK" && zip -q -u base.apk classes.dex )

# 5) align + sign
"$BT/zipalign" -p -f 4 "$WORK/base.apk" "$WORK/aligned.apk"
if [[ -f "$KS" ]]; then
  "$BT/apksigner" sign --ks "$KS" --ks-pass pass:android --key-pass pass:android \
    --ks-key-alias probe --out "$OUT" "$WORK/aligned.apk"
else
  keytool -genkeypair -keystore "$WORK/dbg.keystore" -storepass android -keypass android \
    -alias probe -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=probe" >/dev/null 2>&1
  "$BT/apksigner" sign --ks "$WORK/dbg.keystore" --ks-pass pass:android --key-pass pass:android \
    --ks-key-alias probe --out "$OUT" "$WORK/aligned.apk"
fi
"$BT/apksigner" verify --print-certs "$OUT" | head -6
echo "OK -> $OUT"
rm -rf "$WORK"
