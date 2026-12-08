# PRE-INSTALL ACCEPTANCE GATE
**Code Commit:** `5c0a772` | **CI Run:** `48119869189` (`AdsControl-iOS-ARM64-Theos`, `259,000` bytes)

| Gate Condition | Result | Evidence |
|---|---|---|
| Original IPA inspected | **PASS** | `LngSi` Mach-O ARM64, `LC_RPATH`, `Info.plist`, `UnityFramework`, `global-metadata.dat` v31 verified. |
| Artifact matches latest code commit | **PASS** | Run `48119869189` built `head_sha=5c0a772`, `status=completed`, `conclusion=success`. |
| ARM64 architecture & MinOS | **PASS** | `Makefile`: `ARCHS := arm64`, `TARGET := iphone:clang:latest:14.0`; `LngSi` MinOS `15.0.0`. |
| Framework dependencies (No CydiaSubstrate) | **PASS** | `AdsControl_FRAMEWORKS = UIKit Foundation QuartzCore CoreGraphics Network`; `Build/control` clean. |
| Packaging & Bundle ID compatibility | **PASS** | `AdsControlLifecycle.m:61-66` skips `.appex`, allows ESign re-signed `CFBundleIdentifier`. |
| Static & Unit/Integration Logic Tests | **PASS** | `static_audit.py`: `56 files, 241 checks, 0 errors`; `test_adscontrol_logic.py`: `29 passed`. |
| Physical iPhone verification | **NOT TESTED** | `DEVICE TEST NOT PERFORMED` (awaits ESign install on physical iPhone). |

**FINAL DECISION:** **READY TO INSTALL** (for ESign injection, dylib loading, launcher, 5-tab Black/White UI, and isolated test harness verification on iPhone; live game staging endpoints remain `BLOCKED` until provided by Wolvesville).
