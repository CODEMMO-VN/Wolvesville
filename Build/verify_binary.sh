#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DYLIB="$ROOT_DIR/AdsControl.dylib"
[ -f "$DYLIB" ] || { echo "ERROR: $DYLIB not found"; exit 1; }
lipo -info "$DYLIB" | grep -q "arm64" || { echo "ERROR: not arm64"; exit 1; }
otool -L "$DYLIB" | grep -q "@executable_path/Frameworks/AdsControl.dylib" || { echo "ERROR: bad install_name"; exit 1; }
otool -L "$DYLIB"
echo "BINARY_VALIDATION=PASS"
