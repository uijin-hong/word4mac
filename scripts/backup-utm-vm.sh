#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 2 ]; then
    echo "Usage: $0 <PATH_TO_UTM_BUNDLE> <OUTPUT_DIR>"
    exit 1
fi

VM_BUNDLE="$1"
OUT_DIR="$2"
SRC_DIR="$(dirname "$VM_BUNDLE")"
VM_NAME="$(basename "$VM_BUNDLE")"
BASE_NAME="$(echo "${VM_NAME%.utm}" | tr ' ' '_')_$(date +%Y%m%d)"
TMP_OUT="/tmp/${BASE_NAME}.utm.tar.zst.tmp"
FINAL_OUT="${OUT_DIR}/${BASE_NAME}.utm.tar.zst"

mkdir -p "$OUT_DIR"
tar -C "$SRC_DIR" -cf - "$VM_NAME" | zstd -T0 -3 -o "$TMP_OUT"
zstd -t "$TMP_OUT"
mv "$TMP_OUT" "$FINAL_OUT"
shasum -a 256 "$FINAL_OUT" > "${FINAL_OUT}.sha256"
ls -lh "$FINAL_OUT" "${FINAL_OUT}.sha256"
cat "${FINAL_OUT}.sha256"
