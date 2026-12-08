# TEST REPORT — `AdsControl` (Windows Static & Logic Verification)

## 1. Static Analysis (`Tests/static_audit.py`)
- **Command:** `python Tests/static_audit.py`
- **Result:** `PASS` (`files=17 checks=72 errors=0`)
- **Scope:** Zero emojis, local `#import` resolution, brace balance, `NS_ASSUME_NONNULL_BEGIN/END`, `__weak` block capture guards, `removeObserver:` in `dealloc`, `@available(iOS 12/13)` guards.

## 2. Windows Unit Tests (`Tests/test_adscontrol_logic.py`)
- **Command:** `python Tests/test_adscontrol_logic.py`
- **Result:** `PASS` (`Ran 6 tests in 0.000s — OK`)
  - `test_safe_area_portrait_notch`: `PASS`
  - `test_safe_area_landscape_notch_and_rotation_roundtrip`: `PASS`
  - `test_panel_adaptive_size_short_landscape`: `PASS`
  - `test_entitlement_offline_and_timeout_never_spoof_active`: `PASS`
  - `test_concurrent_refresh_lock`: `PASS`
  - `test_drag_vs_tap_isolation`: `PASS`

## 3. Script & Manifest Validation
- `Build/build_manifest.json`: `PASS` (`MANIFEST_JSON=OK`)
- `bash -n` on all 5 `Build/*.sh` scripts: `PASS` (`BASH_SYNTAX_EXIT=0`)

## 4. iOS Compile, Simulator & Device Tests (`BLOCKED`)
- **UIKit Compile / `lipo` / `otool`:** `BLOCKED` (missing `clang`, `ld64`, `iPhoneOS.sdk` on Windows).
- **Simulator & iPhone Device Tests:** `NOT RUN` (blocked by missing macOS Xcode & iPhone test device).
