# CHANGELOG (`CHANGELOG.md`)

## v1.0.0-source-ready (2026-12-08)
- Implemented 10-module Objective-C/Objective-C++ `AdsControl` overlay (`17` files in `Source/`).
- Fixed `@available(iOS 13.0, *)` window lookup, `@available(iOS 12.0, *)` `NWPathMonitor` + timeout + double-callback guard, `UIScrollView` adaptive landscape panel, `UIGestureRecognizerDelegate` header drag vs button isolation, cached `NSDateFormatter`, `dealloc` observer cleanup, and `__weak` animation captures.
- Added `Tests/static_audit.py` (`72/72` checks pass) and `Tests/test_adscontrol_logic.py` (`6/6` unit tests pass).
- Added macOS build/verify scripts (`Build/*.sh`, `Build/build_manifest.json`) and `.github/workflows/build-ios-adscontrol.yml`.
