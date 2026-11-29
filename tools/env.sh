#!/usr/bin/env bash
# env.sh — 本工程工具链环境（JDK + Android build-tools）。用法： source tools/env.sh
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}"
for c in "$ANDROID_SDK_ROOT/build-tools/35.0.0" "$ANDROID_SDK_ROOT/build-tools/34.0.0"; do
  [[ -x "$c/aapt2" ]] && export BT="$c" && break
done
if [[ -z "${JAVA_HOME:-}" || ! -x "${JAVA_HOME}/bin/java" ]]; then
  for cand in /opt/homebrew/opt/openjdk/libexec/openjdk.jdk/Contents/Home \
              /opt/homebrew/opt/openjdk@27/libexec/openjdk.jdk/Contents/Home \
              /Library/Java/JavaVirtualMachines/*/Contents/Home; do
    [[ -x "$cand/bin/java" ]] && export JAVA_HOME="$cand" && break
  done
fi
export PATH="${JAVA_HOME}/bin:${BT}:${ANDROID_SDK_ROOT}/platform-tools:${PATH}"
export PLATFORM="${PLATFORM:-$ANDROID_SDK_ROOT/platforms/android-35/android.jar}"
echo "JAVA_HOME=$JAVA_HOME"; echo "BT=$BT"; echo "PLATFORM=$PLATFORM"
