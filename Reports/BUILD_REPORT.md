# BUILD REPORT — `AdsControl` (`Làng Sói v5.40.1196`)

- **Status:** `BLOCKED` (Binary Mach-O compilation cannot run on this Windows host)
- **Host OS:** `Microsoft Windows NT 10.0.26100.0` (Windows 11 x64)
- **Preflight Log:** `Logs/windows_preflight.log`

## 1. Toolchain Verification Results
- **Missing on Windows Host:** `clang`, `clang++`, `ld64`, `lld-link`, `xcodebuild`, `codesign`, `ldid`, `zsign`, `dpkg-deb`, `Theos`, `iPhoneOS.sdk`.
- **Available on Host:** `git`, `python` (3.13/3.12), `tar`.

## 2. Created Source & Build Automation
- **Objective-C/Objective-C++ Source (`Source/`):**
  - `AdsOverlayTheme.h` / `.m`
  - `AdsFloatingPositionStore.h` / `.m`
  - `AdsFloatingDragHandler.h` / `.m`
  - `AdsFloatingLauncher.h` / `.m`
  - `AdsEntitlementService.h` / `.m`
  - `AdsStatusPresenter.h` / `.m`
  - `AdsControlPanel.h` / `.m`
  - `AdsControlLifecycle.h` / `.m`
  - `AdsControlEntry.mm`
- **Build Scripts (`Build/`):**
  - `Build/build_adscontrol.sh` (macOS Xcode `clang++ -arch arm64` + `dpkg-deb` + `lipo`/`otool`/`shasum`)
  - `Build/control` (Debian package metadata for `AdsControl.deb`)
  - `Build/verify_env.ps1` (Windows preflight & SHA256 generator)

## 3. Artifacts Not Generated (Reason)
- `AdsControl.dylib`: **Not built** (requires macOS Xcode `iPhoneOS.sdk` + `clang++`/`ld64` or Theos + iOS SDK).
- `AdsControl.deb`: **Not built** (requires compiled `AdsControl.dylib` + `dpkg-deb`).
- `LàngSói_AdsControl_v1.0.ipa`: **Not built** (no fake/empty IPA created; original `Làng Sói-5.40.1196.ipa` untouched).
