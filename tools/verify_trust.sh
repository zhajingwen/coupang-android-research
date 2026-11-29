#!/usr/bin/env bash
# verify_trust.sh — 一条命令采集「设备信任档」三件套，用于 403→200 闭环的判定。
#
#   1. getprop       （可被 ROM 伪造，仅作对照）
#   2. TEE 硬件证明  （attprobe：deviceLocked / verifiedBootState / challenge）
#   3. Coupang 实测  （pdp_once.py：SDP 2333 PDP 的 403 / 200）
#
# 用法： bash tools/verify_trust.sh [serial] [tag]
# 产物： deliverables/evidence/stage22/<tag>_{props,att,pdp}.txt
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WS="$(cd "$HERE/.." && pwd)"
SERIAL="${1:-9dddab12}"
TAG="${2:-run}"
OUT="$WS/deliverables/evidence/stage22"
mkdir -p "$OUT"

echo "### 1. getprop (可伪造，仅对照)  [$SERIAL]"
adb -s "$SERIAL" shell 'getprop | grep -E "ro\.boot\.verifiedbootstate|ro\.boot\.flash\.locked|ro\.debuggable|ro\.build\.tags|ro\.build\.type|ro\.lineage|ro\.build\.fingerprint|ro\.product\.model|ro\.build\.version\.release"' \
  | tee "$OUT/${TAG}_props.txt"

echo
echo "### 2. TEE 硬件证明 (attprobe)"
if adb -s "$SERIAL" shell pm list packages 2>/dev/null | grep -q com.probe.att; then
  adb -s "$SERIAL" shell am broadcast -a com.probe.att.RUN -n com.probe.att/.R \
      --es challenge "stage22-${TAG}-$(date +%s)" >/dev/null 2>&1
  sleep 5
  adb -s "$SERIAL" shell run-as com.probe.att cat files/att.txt 2>/dev/null | tee "$OUT/${TAG}_att.txt"
else
  echo "com.probe.att 未安装 —— 先跑： adb -s $SERIAL install -r builds/attprobe.apk"
fi

echo
echo "### 3. Coupang SDP 实测 (pdp_once)"
CP_SERIAL="$SERIAL" python3 "$WS/tools/pdp_once.py" 2>&1 | tee "$OUT/${TAG}_pdp.txt"

echo
echo "--- 判定 ---"
if grep -q 'deviceLocked      = true' "$OUT/${TAG}_att.txt" 2>/dev/null \
   && grep -q 'verifiedBootState = 0' "$OUT/${TAG}_att.txt" 2>/dev/null; then
  echo "TEE: 真锁态 + Verified(green) —— 硬件证明链合格"
else
  echo "TEE: 非真锁态（deviceLocked=false 或 bootState≠0）—— 硬件证明链不合格"
fi
if grep -q '^STATUS : 200' "$OUT/${TAG}_pdp.txt" 2>/dev/null; then
  echo "SDP: 200 ✅"
else
  echo "SDP: 非 200 ❌ ($(grep -m1 '^STATUS' "$OUT/${TAG}_pdp.txt" 2>/dev/null))"
fi
