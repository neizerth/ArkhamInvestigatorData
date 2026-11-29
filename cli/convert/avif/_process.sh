#!/bin/bash
set -e

infile="$1"
out_file="$2"

echo "current directory: $(pwd)"
echo "infile: $infile"
echo "out_file: $out_file"

# Force BT.709 / sRGB / BT.601 + YUV420 for broad mobile decoder support (e.g. Xiaomi)
avifenc --depth 8 --yuv 420 --cicp 1/13/6 "$infile" "$out_file"