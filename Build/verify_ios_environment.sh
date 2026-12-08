#!/usr/bin/env bash
set -euo pipefail
echo "[VERIFY iOS ENV]"
command -v xcrun >/dev/null 2>&1 || { echo "ERROR: xcrun not found (macOS Xcode required)"; exit 1; }
SDK_PATH="$(xcrun --sdk iphoneos --show-sdk-path)"
CLANG="$(xcrun --sdk iphoneos --find clang++)"
[ -d "$SDK_PATH" ] || { echo "ERROR: iPhoneOS SDK missing"; exit 1; }
echo "SDK=$SDK_PATH"
echo "CLANG=$CLANG"
"$CLANG" --version | head -n 1
