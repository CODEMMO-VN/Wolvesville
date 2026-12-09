# iOS Installation and Loading Verification

- **Theos ARM64 Packaging (`Makefile`):** `ARCHS := arm64`, `TARGET := iphone:clang:latest:14.0`, `AdsControl_FRAMEWORKS = UIKit Foundation QuartzCore CoreGraphics Network`.
- **All Active Source Files Compiled (`VERIFIED_STATIC`):** Confirmed `PlayerCardRoleRenderer.m`, `ShowAllPlayerRolesController.m`, `MiscThrowItemController.m`, `MiscManager.m`, `MiscSectionView.m`, `Il2CppRuntimeBridge.m`, `AdsControlLifecycle.m`, and `AdsControlEntry.mm` are listed in `Makefile` (`AdsControl_FILES`), and removed Voice/IdxTo files are excluded.
- **On-Device IPA Install, Dylib Load & Runtime Logs (`BLOCKED`):** No physical iPhone or jailbroken/ESign test device is connected in this environment.
