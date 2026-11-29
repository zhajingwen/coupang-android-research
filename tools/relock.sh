#!/usr/bin/env bash
# relock.sh — 阶段二十二：把测试机切成「真锁态」，用于 SDP 403→200 闭环。
#
#   bash tools/relock.sh check   [serial]    # 设备须在 fastboot；看 product / anti / unlocked
#   bash tools/relock.sh flash   [serial]    # 刷官方 fastboot 包（不锁，flash_all.sh）
#   bash tools/relock.sh lock    [serial]    # fastboot oem lock（真锁态）
#   bash tools/relock.sh unlock  [serial]    # 回退：fastboot oem unlock（可能需 Mi Unlock 帐号）
#
# 说明：锁之前必须先刷完整官方包，否则锁上后 verified boot 不过 → 无法开机。
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WS="$(cd "$HERE/.." && pwd)"
SERIAL="${2:-9dddab12}"
ROM="${ROM_DIR:-/tmp/dipper_rom/dipper_global_images_V12.0.3.0.QEAMIXM_20211213.0000.00_10.0_global}"
CMD="${1:-check}"

fb() { fastboot -s "$SERIAL" "$@"; }

case "$CMD" in
  check)
    echo "== fastboot devices =="
    fastboot devices
    echo "== getvar =="
    for v in product anti unlocked current-slot secure version-baseband; do
      printf '%-16s ' "$v"
      fb getvar "$v" 2>&1 | head -1
    done
    ;;
  flash)
    [[ -f "$ROM/flash_all.sh" ]] || { echo "缺少 $ROM/flash_all.sh"; exit 1; }
    echo "== 刷入 $ROM （不锁）=="
    ( cd "$ROM" && bash flash_all.sh -s "$SERIAL" ) 2>&1 | tee "$WS/builds/logs/flash_all_$(date +%H%M%S).log"
    ;;
  lock)
    echo "== 锁定 bootloader =="
    fb oem lock 2>&1 | tee -a "$WS/builds/logs/relock.log"
    echo "== 重启 =="
    fb reboot 2>&1 | tee -a "$WS/builds/logs/relock.log"
    ;;
  unlock)
    echo "== 解锁（可能失败：Xiaomi 需 Mi Unlock 工具+帐号）=="
    fb oem unlock 2>&1 | tee -a "$WS/builds/logs/relock.log"
    fb flashing unlock 2>&1 | tee -a "$WS/builds/logs/relock.log"
    ;;
  *)
    echo "用法: $0 {check|flash|lock|unlock} [serial]"; exit 2;;
esac
