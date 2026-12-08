#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$ROOT_DIR/Source"
BUILD_DIR="$ROOT_DIR/Build"
LOG_DIR="$ROOT_DIR/Logs"
mkdir -p "$BUILD_DIR/obj" "$LOG_DIR"

SDK_PATH="$(xcrun --sdk iphoneos --show-sdk-path)"
CLANG="$(xcrun --sdk iphoneos --find clang++)"
MIN_IOS="14.0"

echo "[1/4] Compiling AdsControl.dylib (arm64, iPhoneOS SDK: $SDK_PATH)..." | tee "$LOG_DIR/build_macos.log"
"$CLANG" -arch arm64 -isysroot "$SDK_PATH" -miphoneos-version-min="$MIN_IOS" \
  -fobjc-arc -fvisibility=hidden -O2 -Wall -Wextra \
  -dynamiclib -install_name "@executable_path/Frameworks/AdsControl.dylib" \
  -framework UIKit -framework Foundation -framework QuartzCore -framework CoreGraphics -framework Network \
  "$SRC_DIR/AdsOverlayTheme.m" \
  "$SRC_DIR/AdsFloatingPositionStore.m" \
  "$SRC_DIR/AdsFloatingDragHandler.m" \
  "$SRC_DIR/AdsFloatingLauncher.m" \
  "$SRC_DIR/AdsEntitlementService.m" \
  "$SRC_DIR/AdsStatusPresenter.m" \
  "$SRC_DIR/AdsDiagnosticLogger.m" \
  "$SRC_DIR/Il2CppRuntimeBridge.m" \
  "$SRC_DIR/HiddenRolesModels.m" \
  "$SRC_DIR/HiddenRolesLogger.m" \
  "$SRC_DIR/RoleDataValidator.m" \
  "$SRC_DIR/PlayerRoleRepository.m" \
  "$SRC_DIR/MatchStateTracker.m" \
  "$SRC_DIR/TestDataProvider.m" \
  "$SRC_DIR/HiddenRolesPresenter.m" \
  "$SRC_DIR/HiddenRolesManager.m" \
  "$SRC_DIR/HiddenRolesSectionView.m" \
  "$SRC_DIR/MiscModels.m" \
  "$SRC_DIR/MiscSettings.m" \
  "$SRC_DIR/MiscVoiceWhenDeadController.m" \
  "$SRC_DIR/MiscVoiceWhenMutedController.m" \
  "$SRC_DIR/MiscIdxToController.m" \
  "$SRC_DIR/MiscThrowItemController.m" \
  "$SRC_DIR/MiscManager.m" \
  "$SRC_DIR/MiscSectionView.m" \
  "$SRC_DIR/AdsControlPanel.m" \
  "$SRC_DIR/AdsControlLifecycle.m" \
  "$SRC_DIR/AdsControlEntry.mm" \
  -o "$ROOT_DIR/AdsControl.dylib" 2>&1 | tee -a "$LOG_DIR/build_macos.log"

echo "[2/4] Verifying Mach-O architecture and dependencies..." | tee -a "$LOG_DIR/build_macos.log"
lipo -info "$ROOT_DIR/AdsControl.dylib" | tee -a "$LOG_DIR/build_macos.log"
otool -L "$ROOT_DIR/AdsControl.dylib" | tee -a "$LOG_DIR/build_macos.log"

if command -v dpkg-deb >/dev/null 2>&1; then
  echo "[3/4] Packaging AdsControl.deb..." | tee -a "$LOG_DIR/build_macos.log"
  STAGE="$BUILD_DIR/deb_stage"
  rm -rf "$STAGE"
  mkdir -p "$STAGE/DEBIAN" "$STAGE/Library/MobileSubstrate/DynamicLibraries"
  cp "$BUILD_DIR/control" "$STAGE/DEBIAN/control"
  cp "$ROOT_DIR/AdsControl.dylib" "$STAGE/Library/MobileSubstrate/DynamicLibraries/AdsControl.dylib"
  printf '{\n  Filter = {\n    Bundles = ( "com.Heallios.WerewolvesVoiceOnline" );\n  };\n}\n' > "$STAGE/Library/MobileSubstrate/DynamicLibraries/AdsControl.plist"
  dpkg-deb --root-owner-group -b "$STAGE" "$ROOT_DIR/AdsControl.deb" | tee -a "$LOG_DIR/build_macos.log"
fi

echo "[4/4] Generating SHA256SUMS.txt..." | tee -a "$LOG_DIR/build_macos.log"
shasum -a 256 "$ROOT_DIR/AdsControl.dylib" > "$ROOT_DIR/Reports/SHA256SUMS.txt"
[ -f "$ROOT_DIR/AdsControl.deb" ] && shasum -a 256 "$ROOT_DIR/AdsControl.deb" >> "$ROOT_DIR/Reports/SHA256SUMS.txt"
