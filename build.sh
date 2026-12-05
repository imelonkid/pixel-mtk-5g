#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT_DIR"

VERSION="$(grep '^version=' module.prop | head -n 1 | cut -d'=' -f2 | tr -d '\r')"
OUT_DIR="$ROOT_DIR/dist"
OUT_ZIP="$OUT_DIR/pixel-mtk-5g-${VERSION}.zip"

echo "==> Checking POSIX shell syntax..."
sh -n customize.sh
sh -n service.sh
sh -n uninstall.sh
sh -n META-INF/com/google/android/update-binary

echo "==> Packaging ${OUT_ZIP}..."
mkdir -p "$OUT_DIR"
rm -f "$OUT_ZIP"

zip -r9 "$OUT_ZIP" \
  META-INF/com/google/android/update-binary \
  META-INF/com/google/android/updater-script \
  module.prop \
  customize.sh \
  service.sh \
  uninstall.sh \
  -x "*.DS_Store"

echo "==> Done:"
ls -lh "$OUT_ZIP"
unzip -l "$OUT_ZIP"
