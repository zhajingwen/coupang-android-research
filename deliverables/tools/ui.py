#!/usr/bin/env python3
"""Tiny UI helper: dump UI, tap by text, list texts.

usage:
  python3 tools/ui.py list
  python3 tools/ui.py tap "<text>"
  python3 tools/ui.py shot <out.png>
"""
import os
import re
import subprocess
import sys
import time

SERIAL = os.environ.get("ADB_SERIAL", "9dddab12")


def sh(cmd):
    return subprocess.run(["adb", "-s", SERIAL, "shell"] + cmd, capture_output=True, text=True).stdout


def dump():
    sh(["uiautomator", "dump", "/sdcard/ui_dump.xml"])
    out = subprocess.run(["adb", "-s", SERIAL, "shell", "cat", "/sdcard/ui_dump.xml"],
                         capture_output=True, text=True).stdout
    nodes = []
    for m in re.finditer(r'text="([^"]*)"[^>]*?bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', out):
        t = m.group(1)
        if not t.strip():
            continue
        x = (int(m.group(2)) + int(m.group(4))) // 2
        y = (int(m.group(3)) + int(m.group(5))) // 2
        nodes.append((t, x, y))
    return nodes


def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else "list"
    if cmd == "list":
        for t, x, y in dump():
            print(f"{t[:48]!r:52s} ({x},{y})")
    elif cmd == "tap":
        want = sys.argv[2]
        for t, x, y in dump():
            if want.lower() in t.lower():
                print("tap", t, (x, y))
                sh(["input", "tap", str(x), str(y)])
                return
        print("not found:", want)
    elif cmd == "shot":
        sh(["screencap", "-p", "/sdcard/shot.png"])
        subprocess.run(["adb", "-s", SERIAL, "pull", "/sdcard/shot.png", sys.argv[2]],
                       capture_output=True)
        print("saved", sys.argv[2])
    time.sleep(0.3)


if __name__ == "__main__":
    main()
