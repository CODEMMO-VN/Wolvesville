#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bash "$ROOT_DIR/Build/verify_ios_environment.sh"
bash "$ROOT_DIR/Build/build_adscontrol.sh"
bash "$ROOT_DIR/Build/verify_binary.sh"
if [ -f "$ROOT_DIR/AdsControl.deb" ]; then
  bash "$ROOT_DIR/Build/verify_package.sh"
fi
