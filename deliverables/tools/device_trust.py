#!/usr/bin/env python3
"""Check whether a connected Android device can produce a *trusted* key
attestation chain (the gate that decides PDP/PLP/search access on Coupang).

The SDK inside com.coupang.mobile generates an "App Attest Key" with
KeyGenParameterSpec.setAttestationChallenge(); the resulting certificate chain
carries verifiedBoot / deviceLocked / osVersion / patchLevel, signed by the
device TEE (or StrongBox).  Only a green, locked, non-debuggable device can
assert "verified boot", which is what the high-trust tier requires.

Usage:
  python3 tools/device_trust.py [--serial SERIAL]

Exit code 0 = likely trusted, 2 = likely rejected, 1 = cannot determine.
"""
import argparse
import subprocess
import sys

PROPS = ("ro.boot.verifiedbootstate", "ro.boot.flash.locked", "ro.debuggable",
         "ro.boot.veritymode", "ro.build.tags", "ro.product.first_api_level")


def sh(serial, cmd):
    return subprocess.run(["adb", "-s", serial, "shell", cmd],
                          capture_output=True, text=True).stdout.strip()


def pick_serial(explicit):
    if explicit:
        return explicit
    out = subprocess.run(["adb", "devices"], capture_output=True, text=True).stdout
    devs = [l.split()[0] for l in out.splitlines()[1:] if l.strip().endswith("device")]
    return devs[0] if devs else None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--serial")
    a = ap.parse_args()
    serial = pick_serial(a.serial)
    if not serial:
        print("no device/emulator attached")
        return 1
    print(f"device: {serial}")
    vals = {}
    for p in PROPS:
        vals[p] = sh(serial, f"getprop {p}")
        print(f"  {p:32s} {vals[p] or '(empty)'}")

    boot = (vals["ro.boot.verifiedbootstate"] or "").lower()
    locked = vals["ro.boot.flash.locked"]
    debuggable = vals["ro.debuggable"]
    tags = vals["ro.build.tags"]

    checks = [
        ("verified boot = green", boot == "green"),
        ("bootloader locked (flash.locked=1)", locked == "1"),
        ("not debuggable (ro.debuggable=0)", debuggable == "0"),
        ("release-keys build", "release-keys" in tags),
    ]
    print()
    for name, ok in checks:
        print(f"  [{'✓' if ok else '✗'}] {name}")

    if all(ok for _, ok in checks):
        print("\n=> 该设备应能产出“已验证启动”的证明链：PDP/PLP/搜索预计放行。")
        print("   接着跑： python3 tools/pdp_once.py --serial", serial)
        return 0
    print("\n=> 该设备无法断言 verified boot（模拟器 / 解锁 / 自定义 ROM / userdebug）,")
    print("   高价值路由（PDP / PLP 入口 / 搜索）预计仍 403。")
    print("   换一台出厂系统、未解锁、未 root 的手机即可（任何网络、任何国家）。")
    return 2


if __name__ == "__main__":
    sys.exit(main())
