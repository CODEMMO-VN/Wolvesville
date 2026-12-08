#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEB="$ROOT_DIR/AdsControl.deb"
[ -f "$DEB" ] || { echo "ERROR: $DEB not found"; exit 1; }
dpkg-deb -I "$DEB"
dpkg-deb -c "$DEB"
echo "PACKAGE_VALIDATION=PASS"
