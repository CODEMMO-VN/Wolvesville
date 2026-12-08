# HONEST ENGINEERING DASHBOARD (`TASK_DASHBOARD.md`)

| Metric | Value | Status |
|---|---|---|
| **Source Files Discovered** | `17` | `PASS` (`Source/*.h`, `*.m`, `*.mm`) |
| **Source Files Reviewed** | `17` | `PASS` (Read 100% line-by-line) |
| **Source Files Modified** | `6` | `PASS` (`AdsControlLifecycle.m`, `AdsControlPanel.h/.m`, `AdsEntitlementService.h/.m`, `AdsStatusPresenter.m`, `AdsFloatingDragHandler.m`, `AdsFloatingLauncher.m`) |
| **Static Checks** | `72 / 72 passed` | `PASS` (`Tests/static_audit.py`) |
| **Unit Tests** | `6` | `PASS` (`Tests/test_adscontrol_logic.py`) |
| **Unit Tests Passed** | `6` | `PASS` |
| **Unit Tests Failed** | `0` | `PASS` |
| **Unit Tests Blocked** | `0` (Windows logic) / `iOS UIKit runtime` | `BLOCKED` (iOS runtime) |
| **Build Attempts** | `2` (`windows_preflight.ps1`, `verify_env.ps1`) | `BLOCKED` (no iOS toolchain) |
| **Successful Builds** | `0` | `BLOCKED` |
| **Binary Validation** | `BLOCKED` | `BLOCKED` (no `AdsControl.dylib`) |
| **Package Validation** | `BLOCKED` | `BLOCKED` (no `AdsControl.deb` / `.ipa`) |
| **Simulator Tests** | `NOT STARTED` | `BLOCKED` (requires macOS Xcode) |
| **Device Tests** | `NOT STARTED` | `BLOCKED` (requires iPhone) |
| **Open Issues** | `0` (static) | `PASS` |
| **Blocked Dependencies** | `macOS + Xcode (clang++, ld64, iPhoneOS.sdk, codesign) + dpkg-deb + iPhone` | `BLOCKED` |

## Kiến trúc Native iOS vs Unity C# (Phần 1.1)
- **Implementation chính tại `ADS_CONTROL_OUTPUT/Source/`:** Native iOS Objective-C/Objective-C++ (`17` file) để biên dịch `AdsControl.dylib` cho ESign, không phụ thuộc Unity source.
- **Unity C# (đã cung cấp trong chat ở phiên trước):** Chỉ là bản thiết kế tham khảo nếu sau này tiếp cận được Unity Project gốc của `Helios`. Không trộn lẫn vào `ADS_CONTROL_OUTPUT/Source/`.
