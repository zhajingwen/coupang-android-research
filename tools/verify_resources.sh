#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# verify_resources.sh —— 对拍"重建包 vs 官方包"的每一个编译后 XML
#
# 逐文件用 aapt2 dump xmltree 导出二进制 XML 树，去掉行号后比对。
# 预期结果：只有 1 个文件不同（res/xml/network_security_config.xml，我们故意的）。
# 任何额外差异 = 资源被改动/损坏，不允许出厂。
#
# 用法： bash tools/verify_resources.sh <APK> [OFFICIAL_APK]
# 退出码： 0 通过 / 1 资源损坏 / 2 自检未真正执行（空转，视为失败）
# ---------------------------------------------------------------------------
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-/opt/homebrew/share/android-commandlinetools}"
BT="$ANDROID_SDK_ROOT/build-tools/34.0.0"
AAPT2="$BT/aapt2"
export AAPT2

TARGET="${1:?用法: verify_resources.sh <APK> [OFFICIAL_APK]}"
OFFICIAL="${2:-$ROOT/samples/base.apk}"
WORK="$(mktemp -d /tmp/cp_verify.XXXXXX)"
export WORK
trap 'rm -rf "$WORK"' EXIT

unzip -Z1 "$OFFICIAL" | grep -E '^res/.*\.xml$' | sort > "$WORK/list.txt"
total=$(wc -l < "$WORK/list.txt" | tr -d ' ')
echo "对拍 $total 个 XML 资源：$(basename "$TARGET") vs $(basename "$OFFICIAL")"

dump_one() { # $1=file-in-apk $2=tag $3=apk
  local f="$1" tag="$2" apk="$3"
  local o="$WORK/$tag/$(echo "$f" | tr '/' '_')"
  [ -s "$o" ] && return 0
  "$AAPT2" dump xmltree --file "$f" "$apk" 2>/dev/null \
    | sed -E 's/ \(line=[0-9]+\)//g' > "$o"
}
export -f dump_one

mkdir -p "$WORK/off" "$WORK/prb"
xargs -P 16 -d '\n' -I @LINE bash -c 'dump_one "$1" off "$2"' _ @LINE < "$WORK/list.txt" 2>/dev/null \
  || true
# 上面 -I 用法在部分 xargs 上不兼容，回退到 while-read 并行
if [ "$(ls "$WORK/off" | wc -l)" -lt "$total" ]; then
  ( while IFS= read -r f; do dump_one "$f" off "$OFFICIAL"; done < "$WORK/list.txt" ) &
  P1=$!
  ( while IFS= read -r f; do dump_one "$f" prb "$TARGET";   done < "$WORK/list.txt" ) &
  P2=$!
  wait $P1 $P2 2>/dev/null
else
  ( while IFS= read -r f; do dump_one "$f" prb "$TARGET"; done < "$WORK/list.txt" ) &
  wait $!
fi

noff=$(ls "$WORK/off" | wc -l | tr -d ' ')
nprb=$(ls "$WORK/prb" | wc -l | tr -d ' ')
echo "导出：官方 $noff / 目标 ${nprb}（应为 $total 或略少：部分非资源 XML 无法 dump）"
if [ "$noff" -lt 100 ] || [ "$nprb" -lt 100 ]; then
  echo "RESULT: INCONCLUSIVE —— 导出几乎为空，本次对拍无效"
  exit 2
fi

diff -rq "$WORK/off" "$WORK/prb" 2>&1 | grep '^Files' \
  | sed "s|Files $WORK/off/||; s| and $WORK/prb/.*||" | sort > "$WORK/diff.txt"

n=$(wc -l < "$WORK/diff.txt" | tr -d ' ')
echo "差异文件数: $n"
if [ "$n" -eq 0 ]; then
  echo "RESULT: IDENTICAL"; exit 0
fi
cat "$WORK/diff.txt"
extra=$(grep -v '^res_xml_network_security_config\.xml$' "$WORK/diff.txt" || true)
if [ -z "$extra" ]; then
  echo "RESULT: OK（仅 nsc 差异，符合预期）"; exit 0
fi
echo "RESULT: DAMAGED —— 以下文件出现非预期差异："
echo "$extra"
exit 1
