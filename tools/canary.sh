#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# canary.sh —— 仪器自检（规则 0）：任何归因实验之前的强制门禁
#
# 用法:
#   bash tools/canary.sh [--serial 9dddab12] [--apk builds/probe_pristine30.apk]
#
# 五道闸，任一不过即 exit 1，并明确打印"仪器不可信，禁止继续归因"：
#   1 资源逐字节对拍（res_parity.py PASS）
#   2 冷启动无 FATAL / InflateException
#   3 首屏有实际渲染内容（UI 文本节点数达标）
#   4 已知应当 200 的页面确实 200（App 真实导航路径）
#   5 详情页 top activity 是目标 Activity，不是 ErrorLandingActivity
# ---------------------------------------------------------------------------
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-/opt/homebrew/share/android-commandlinetools}"
ADB="$ANDROID_SDK_ROOT/platform-tools/adb"

SERIAL="9dddab12"
APK="$ROOT/builds/probe_pristine30.apk"
PKG="com.coupang.mobile"
MIN_TEXT_NODES=15

while [ $# -gt 0 ]; do
  case "$1" in
    --serial) SERIAL="$2"; shift 2;;
    --apk)    APK="$2";    shift 2;;
    *) echo "未知参数: $1"; exit 2;;
  esac
done

fail() { echo; echo "❌ CANARY FAIL: $1"; echo "仪器不可信 —— 禁止在本次实验里做任何归因。"; exit 1; }

echo "== 闸1: 资源逐字节对拍 =="
python3 "$ROOT/tools/res_parity.py" "$APK" | tail -5 || fail "res_parity 未通过"
python3 "$ROOT/tools/res_parity.py" "$APK" | grep -q 'RESULT: PASS' || fail "资源与官方不一致"

echo "== 闸2: 冷启动无崩溃 =="
"$ADB" -s "$SERIAL" shell am force-stop "$PKG" >/dev/null 2>&1
"$ADB" -s "$SERIAL" logcat -c >/dev/null 2>&1
"$ADB" -s "$SERIAL" shell am start -W -n "$PKG/.activity.SplashActivity" >/dev/null 2>&1
sleep 14
crash=$("$ADB" -s "$SERIAL" logcat -d 2>/dev/null | grep -cE 'FATAL EXCEPTION|InflateException|Resources\$NotFound')
echo "   崩溃信号数: $crash"
[ "$crash" -eq 0 ] || fail "启动/首屏出现客户端崩溃（$crash 条）"

echo "== 闸3: 首屏确实渲染了内容 =="
"$ADB" -s "$SERIAL" shell uiautomator dump /sdcard/canary.xml >/dev/null 2>&1
nodes=$("$ADB" -s "$SERIAL" shell cat /sdcard/canary.xml 2>/dev/null | grep -oE 'text="[^"]+"' | wc -l | tr -d ' ')
echo "   可见文本节点: ${nodes}（阈值 ${MIN_TEXT_NODES}）"
[ "${nodes:-0}" -ge "$MIN_TEXT_NODES" ] || fail "首屏没有实际内容（空白/错误页？）"

echo "== 闸4: 已知应当 200 的路由 =="
"$ADB" -s "$SERIAL" logcat -c >/dev/null 2>&1
"$ADB" -s "$SERIAL" shell am broadcast -a com.coupang.probe.HTTP -p "$PKG" \
  --es u "https://cmapi.coupang.com/v3/categories/all" --es v "/probe" >/dev/null 2>&1
st=""
for _ in $(seq 1 12); do
  sleep 1.2
  st=$("$ADB" -s "$SERIAL" logcat -d -s CPHTTP 2>/dev/null | sed 's/^.*CPHTTP *: //' | grep -oE '^[0-9]{3}' | head -1)
  [ -n "$st" ] && break
done
echo "   categories/all -> ${st:-无响应}"
[ "$st" = "200" ] || fail "基线路由没有 200（环境/网络/签名任一可能坏了，先修仪器）"

echo "== 闸5: 详情页不是崩溃兜底页 =="
top=$("$ADB" -s "$SERIAL" shell dumpsys activity activities 2>/dev/null | grep -m1 topResumedActivity)
echo "   当前: $top"
echo "$top" | grep -q 'ErrorLandingActivity' && fail "当前停在 ErrorLandingActivity（崩溃兜底页）"

echo
echo "✅ CANARY PASS —— 仪器可信，可以开始测量。"
echo "   记住规则 2：这一轮只允许改动一个变量。"
