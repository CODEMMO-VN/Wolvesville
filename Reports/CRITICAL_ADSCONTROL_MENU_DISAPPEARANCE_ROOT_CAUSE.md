# CRITICAL ROOT CAUSE REPORT — ADSCONTROL PERMANENT MENU DISAPPEARANCE

- **Branch / Code Commit:** `main` / `d4e7aee6c0ff82888d710dc917dce7e007cf45f2` (`d4e7aee`)
- **CI Build:** GitHub Actions Run `#109` (`48562286981`) — `Success` (`55s`), Artifact `AdsControl-iOS-ARM64-Theos` (`320 KB`, `sha256:38eff2a45c56fe5a5b41c470fd3c31a186d36b60781cbd576d4d218cdcc3f7da`)

---

## 1. Exact Root Cause

Two interacting defects caused the menu/launcher to break immediately when **AdsControl** was enabled **and** fail to appear on every subsequent game restart:

1. **Inherited Superclass Swizzle Collision (`Source/Il2CppRuntimeBridge.m`, `swizzleEntries`):**
   - `gBannerWindowHooks` (`GADBannerView`, `GAMBannerView`, `GADNativeTemplateView`) swizzled `@selector(didMoveToWindow)` using `class_getInstanceMethod(cls, sel)` without checking whether `cls` actually overrode the method from its superclass (`UIView`).
   - Because `class_getInstanceMethod` walks the superclass chain, `method_setImplementation(m, replacement)` **overwrote `-[UIView didMoveToWindow]` globally for all `UIView` instances** (including `AdsFloatingLauncher`, `AdsControlPanel`, `AdsControlOverlayContainerView`, and `UIWindow`), and on the subclass iteration (`GAMBannerView : GADBannerView`) stored `(IMP)adscontrol_gadBannerDidMoveToWindow` into `origIMP` — causing infinite recursion / stack overflow whenever a subclass invoked `didMoveToWindow`.
   - The same subclass-inheritance hazard existed for `gPresentHooks` (`GAMInterstitialAd : GADInterstitialAd`).

2. **Startup Initialization Order Coupled to Persisted `adsControlEnabled = YES` (`Source/AdsControlLifecycle.m`, `ensureOverlayAttached`):**
   - When the user enabled AdsControl, `AdsControlSettings` persisted `com.heallios.adscontrol.adsControlEnabled = YES` to `NSUserDefaults`.
   - On every subsequent launch, `ensureOverlayAttached` executed `self.entitlementService.adsControlEnabled = self.settings.adsControlEnabled` and `applyAdsControlTestSuppressionWithEnabled:YES` **before** constructing `self.overlayRoot` and `self.launcher`.
   - Consequently, any swizzle/runtime failure inside `applyAdsControlTestSuppressionWithEnabled:YES` prevented `self.overlayRoot` and `self.launcher` from ever being created, making the menu permanently disappear across restarts.
   - Additionally, `-[AdsControlSettings adsControlEnabled]` read `boolForKey:` directly without validating `NSNumber` type safety.

---

## 2. Failure Event Sequence

1. **First Launch (`adsControlEnabled == NO`):** `ensureOverlayAttached` skips `applyAdsControlTestSuppressionWithEnabled:YES`; `installAdMobSuppressionHooksIfNeeded` does not run; `overlayRoot` and `launcher` are created normally.
2. **User Enables AdsControl:** `AdsControlSettings` persists `adsControlEnabled = YES` in `NSUserDefaults`, and `setAdsControlEnabled:YES` invokes `applyAdsControlTestSuppressionWithEnabled:YES` -> `installAdMobSuppressionHooksIfNeeded` -> `swizzleEntries` corrupts `-[UIView didMoveToWindow]` / subclass `origIMP`.
3. **Close / Reopen / Restart Game (`adsControlEnabled == YES`):** On every restart, `ensureOverlayAttached` runs `applyAdsControlTestSuppressionWithEnabled:YES` (and `swizzleEntries`) **before** `overlayRoot` and `launcher` are created, reproducing the permanent disappearance.

---

## 3. Files & Methods Changed

- `Source/Il2CppRuntimeBridge.m` (`swizzleEntries`):
  - Added superclass ownership check (`if (m == superM) continue;`) so inherited methods (such as `-[UIView didMoveToWindow]`) are never overwritten globally.
  - Added duplicate-swizzle guard (`if (currentIMP == replacement) continue;`) so `origIMP` can never point to `replacement`.
- `Source/AdsControlLifecycle.m` (`ensureOverlayAttached`):
  - Creates `overlayWindow`, `overlayRoot`, `launcher`, and `dragHandler` **first**, updates `overlayWindow.windowScene` / `frame` / `hidden` safely, and defers persisted `adsControlEnabled = YES` arming via `dispatch_async(dispatch_get_main_queue(), ...)` **after** `launcher` and `overlayRoot` exist.
- `Source/AdsFloatingPositionStore.m` (`-[AdsControlSettings adsControlEnabled]`):
  - Validates `[raw isKindOfClass:[NSNumber class]]` before reading `boolValue`, safely defaulting to `NO` on invalid/corrupted values.

---

## 4. Verification & Test Results

| Category | Status | Evidence |
|---|---|---|
| **STATIC VERIFIED** | PASS | `python Tests/static_audit.py` -> `STATIC_AUDIT files=52 checks=245 errors=0` |
| **UNIT TEST VERIFIED** | PASS | `python Tests/test_adscontrol_logic.py` -> `Ran 64 tests in 0.048s — OK` (`test_adscontrol_menu_disappearance_all_11_scenarios` covers all 11 matrix scenarios) |
| **ARM64 BUILD VERIFIED** | PASS | GitHub Actions Run `#109` (`48562286981`, commit `d4e7aee`) -> `Success` (`55s`), artifact `AdsControl-iOS-ARM64-Theos` (`320 KB`, `sha256:38eff2a45c56fe5a5b41c470fd3c31a186d36b60781cbd576d4d218cdcc3f7da`) |
| **DEVICE VERIFIED** | — | Not executed on physical iPhone in this session |
| **UNVERIFIED** | REQUIRED | Physical iPhone verification of enabling AdsControl -> closing/reopening menu -> force-quitting & relaunching game |
