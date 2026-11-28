#!/usr/bin/env python3
"""Prints the runs of colour down one column of a screenshot, to find a card's y range for a `pop` or `crop`.

Usage: card-edges.py <screenshot.png> [x=140] [min_run=40]
Needs only the standard library: macOS converts the PNG with `sips`; elsewhere pass a 24/32-bit BMP.
"""
import os
import struct
import subprocess
import sys
import tempfile


def load_bmp(path):
    d = open(path, "rb").read()
    off = struct.unpack("<I", d[10:14])[0]
    w, h = struct.unpack("<ii", d[18:26])
    bp = struct.unpack("<H", d[28:30])[0] // 8
    row = (w * bp + 3) & ~3
    top_down, h = h < 0, abs(h)

    def px(x, y):
        i = off + (y if top_down else h - 1 - y) * row + x * bp
        return d[i + 2], d[i + 1], d[i]

    return w, h, px


def main():
    src = sys.argv[1]
    x = int(sys.argv[2]) if len(sys.argv) > 2 else 140
    min_run = int(sys.argv[3]) if len(sys.argv) > 3 else 40
    path = src
    if not src.lower().endswith(".bmp"):
        path = os.path.join(tempfile.mkdtemp(), "shot.bmp")
        subprocess.run(["sips", "-s", "format", "bmp", src, "--out", path], check=True, capture_output=True)
    w, h, px = load_bmp(path)
    bg = px(4, h // 2)
    print(f"{w}x{h}  background #{bg[0]:02X}{bg[1]:02X}{bg[2]:02X}  column x={x}")
    prev, start = None, 0
    for y in range(h + 1):
        c = px(x, y) if y < h else None
        kind = None if c is None else ("bg" if c == bg else "#%02X%02X%02X" % c)
        if kind != prev:
            if prev and prev != "bg" and y - start >= min_run:
                print(f"  {prev}  y {start}-{y - 1}  ({y - start}px)")
            prev, start = kind, y


if __name__ == "__main__":
    main()
