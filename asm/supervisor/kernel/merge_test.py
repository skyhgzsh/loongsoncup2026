#!/usr/bin/env python3
"""Merge kernel.bin + stream + matrix test data into a single memory image.

Output layout (linear byte offset):
  0x000000 - 0x0FFFFF : kernel.bin (padded with zeros to 1 MiB)
  0x100000 - 0x3FFFFF : stream input  (3 MiB, pattern: word = addr + 0x300000)
  0x400000 - 0x40FFFF : matrix A       (128x128 int32, 64 KiB)
  0x410000 - 0x41FFFF : matrix B       (128x128 int32, 64 KiB)
  0x430000 - 0x43FFFF : matrix C_exp   (128x128 int32, 64 KiB)
"""

import argparse, struct, sys
from pathlib import Path

BASE_RAM_SIZE = 0x400000      # 4 MiB
EXT_RAM_END  = 0x440000       # end of matrix C_expected

LAYOUT = [
    # (offset, source_file, label)
    (0x000000, "build/kernel.bin",           "kernel"),
    (0x100000, "test/stream/input.bin",      "stream input"),
    (0x400000, "test/matrix/A.bin",          "matrix A"),
    (0x410000, "test/matrix/B.bin",          "matrix B"),
    (0x430000, "test/matrix/C_expected.bin", "matrix C_exp"),
]


def main():
    parser = argparse.ArgumentParser(description="Merge test data into test.bin")
    parser.add_argument("-o", "--output", default="build/test.bin", help="output path")
    parser.add_argument("--kernel-bin", default="build/kernel.bin")
    parser.add_argument("--cwd", default=".", help="working directory for relative paths")
    args = parser.parse_args()

    cwd = Path(args.cwd).resolve()

    total_size = EXT_RAM_END
    image = bytearray(total_size)

    for offset, src_path, label in LAYOUT:
        src = (cwd / src_path).resolve()
        if not src.exists():
            print(f"WARNING: {label} ({src}) not found, skipping", file=sys.stderr)
            continue
        data = src.read_bytes()
        end = offset + len(data)
        if end > total_size:
            print(f"WARNING: {label} exceeds image boundary, truncating", file=sys.stderr)
            data = data[:total_size - offset]
            end = offset + len(data)
        image[offset:end] = data
        print(f"  {label:20s} @ 0x{offset:06X} size=0x{len(data):X} ({len(data)} B)")

    out = (cwd / args.output).resolve()
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(image)
    print(f"\n  → {out}  (0x{len(image):X} bytes)")


if __name__ == "__main__":
    main()
