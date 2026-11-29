#!/usr/bin/env bash
# stage22_ab.sh — 真锁态 A/B 闭环的分步执行器。
#
#   bash tools/stage22_ab.sh install  [serial]   # 装 attprobe + 探针 App（含 split）
#   bash tools/stage22_ab.sh warm     [serial]   # 起 App 并打一条 /v3/intro 热身
#   bash tools/stage22_ab.sh a        [serial]   # A：刷完官方包但未锁 —— TEE + SDP
#   bash tools/stage22_ab.sh lock     [serial]   # fastboot oem lock → 重启 → 等设备回来
#   bash tools/stage22_ab.sh b        [serial]   # B：已锁、沿用旧数据/旧 lid —— TEE + SDP
#   bash tools/stage22_ab.sh c        [serial]   # C：已锁 + 清数据（重新注册设备） —— TEE + SDP
#
# 依赖：tools/env.sh、builds/attprobe.apk、builds/probe_pristine30.apk、builds/splits_pristine/
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WS="$(cd "$HERE/.." && pwd)"
SERIAL="${2:-9dddab12}"
CMD="${1:-}"
PKG=com.coupang.mobile
A() { adb -s "$SERIAL" "$@"; }

wait_adb() {
  echo "等待 adb 设备 $SERIAL ..."
  adb -s "$SERIAL" wait-for-device
  for _ in $(seq 1 60); do
    [[ "$(A shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == "1" ]] && break
    sleep 3
  done
  A shell getprop sys.boot_completed
}

warm() {
  A logcat -c >/dev/null 2>&1
  A shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
  sleep 8
  A logcat -c >/dev/null 2>&1
  A shell am broadcast -a com.coupang.probe.HTTP -p $PKG \
      --es u "https://cmapi.coupang.com/v3/intro" --es v /intro >/dev/null 2>&1
  sleep 8
  A logcat -d -s CPHTTP 2>/dev/null | tail -1 | cut -c1-160
}

case "$CMD" in
  install)
    wait_adb
    A install -r -g "$WS/builds/attprobe.apk"
    A install-multiple -r -g \
        "$WS/builds/probe_pristine30.apk" \
        "$WS/builds/splits_pristine/split_config.arm64_v8a.apk" \
        "$WS/builds/splits_pristine/split_config.xxhdpi.apk"
    A shell pm list packages | grep -E 'com.coupang.mobile|com.probe.att'
    ;;
  warm)  warm ;;
  a)     warm; bash "$HERE/verify_trust.sh" "$SERIAL" A_stock_unlocked ;;
  b)     warm; bash "$HERE/verify_trust.sh" "$SERIAL" B_stock_locked ;;
  c)
    A shell pm clear $PKG
    sleep 2
    warm
    bash "$HERE/verify_trust.sh" "$SERIAL" C_stock_locked_fresh
    ;;
  lock)
    echo "== 进入 bootloader =="
    A reboot bootloader
    sleep 8
    fastboot -s "$SERIAL" getvar unlocked 2>&1 | head -2
    echo "== oem lock =="
    fastboot -s "$SERIAL" oem lock 2>&1 | tee -a "$WS/builds/logs/relock.log"
    fastboot -s "$SERIAL" reboot 2>&1 | tee -a "$WS/builds/logs/relock.log"
    sleep 20
    wait_adb
    ;;
  *)
    echo "用法: $0 {install|warm|a|lock|b|c} [serial]"; exit 2;;
esac
