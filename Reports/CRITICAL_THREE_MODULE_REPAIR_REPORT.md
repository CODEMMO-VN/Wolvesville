# Wolvesville Toolkit — Critical Three-Module Repair Report

- **Target App:** Wolvesville `5.40.1196` (`UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`)
- **Branch:** `main`
- **Code Commit (ARM64 CI Verified):** `c7175bd24f45f2a98e7559a954ba66fe7d5e6b22` (`c7175bd`)
- **Prior Repair Commits:** `6756d23` (core fixes), `66a5eb3` (forward declaration in `Il2CppRuntimeBridge.m`)
- **Scope:** Strictly limited to 3 modules:
  1. Login Persistence — Remember Login
  2. Ads Bypass — Success Flow
  3. Remove 1st-Night Curtain

*(Unrelated modules — `AnonymousIdentityDisplay`, `Spam Throw Item`, and `F-002 OUT TO HOME` — were not modified.)*

---

## Verification Evidence Matrix

| Verification Layer | Status | Evidence |
|---|---|---|
| **STATICALLY VERIFIED** | PASS | `Tests/static_audit.py`: `STATIC_AUDIT files=52 checks=242 errors=0` |
| **UNIT TEST VERIFIED** | PASS | `Tests/test_adscontrol_logic.py`: `Ran 55 tests in 0.045s — OK` |
| **BUILD VERIFIED** | PASS | GitHub Actions Run `#99` (`48477131118`) on `c7175bd`: `Success` (`51s`), artifact `AdsControl-iOS-ARM64-Theos` (`307 KB`, `sha256:82a43192675943dfdbb1d236202372e2c1788d09e0b511d819613aa1f6495b7d`) |
| **DEVICE RUNTIME VERIFIED** | UNVERIFIED | Not executed on a physical jailbroken/sideloaded iPhone in this session |

---

## 1. Login Persistence — Remember Login

### Root Cause (Static Binary & Metadata Analysis)
- `LoginUiController.<VerifyCodeAndLoginAsync>d__115.MoveNext` (`0x59FCF04`) writes `AutoLoginEmail` (`0x59FD318`) and `loginMethod = 9` (`0x59FD7F0`) via `DataManager.SetBool` / `DataManager.SetInt` without invoking `DataManager.Flush()` / `UnityEngine.PlayerPrefs.Save()` (`0x6A74400`).
- `IEOnLoginFailed` (`0x59F94DC`) invokes `ResetLoginEmailSetting()` (`0x59F5138`), clearing persisted email login flags on failed login attempts.

### Implemented Fix
- Added `-[Il2CppRuntimeBridge flushLoginPreferencesIfNeeded]` (`Source/Il2CppRuntimeBridge.h`, `Source/Il2CppRuntimeBridge.m`), which synchronizes `NSUserDefaults` and invokes `UnityEngine.PlayerPrefs.Save()` (`0` arguments) on the main IL2CPP-attached thread.
- Wired `flushLoginPreferencesIfNeeded` into `Source/AdsControlLifecycle.m` on both `UIApplicationDidEnterBackgroundNotification` (`handleAppDidEnterBackground`) and `UIApplicationWillTerminateNotification` (`handleAppWillTerminate`).

### Verification Status
- **STATICALLY VERIFIED:** `UnityEngine.PlayerPrefs.Save` and lifecycle hooks verified against `dump.cs` / ARM64 disassembly and `static_audit.py`.
- **UNIT TEST VERIFIED:** `test_1_login_persistence_flush_wiring` passed.
- **BUILD VERIFIED:** Compiled in Run `#99` (`c7175bd`).
- **DEVICE RUNTIME VERIFIED:** `UNVERIFIED` (requires physical iPhone login + background/kill/relaunch test).

---

## 2. Ads Bypass — Success Flow

### Root Cause (Static Binary & Metadata Analysis)
- `AdsControl` previously had no runtime hooks suppressing ad presentation.
- `DataAdmin.IsAllowShowInterstitialAds` (`0x59D78E0`) reads `DataAdmin.clientSettingSystemData` (`0x70`) -> `setting` (`0x18`) -> `endMatchAdSetting` (`0x158`) -> `isAllowToShowInterstitialAds` (`bool`, `0x10`).
- `AdsManager.ShowInterstitialAds` (`0x59BA5C8`) -> `AdsService.ShowInterstitialAds` (`0x59BBF68`) -> `AdMobNetwork.LoadedAd.Show` (`0x59D9C04`) -> `GADInterstitialAd presentFromRootViewController:`.
- `GameMiscController.ShowInterstitialAds` (`0x55B8180`) and `ClaimReward.ShowInterstitialAds` (`0x56A2958`) display `UtilityUI.ShowLoadingWaiting(true)` and depend on `InterstitialAdsHideCallback` (`0x59BAA44`) / `fullScreenContentDelegate` (`adDidDismissFullScreenContent:`) to dismiss the loading overlay.

### Implemented Fix
- Added `AdsDiagnosticEventState` (`AD_REQUESTED`, `AD_LOAD_STARTED`, `AD_LOADED`, `AD_DISPLAYED`, `AD_DISMISSED`, `AD_FAILED`, `AD_SUPPRESSED_BY_TEST_MODE`, `REWARD_CALLBACK_RECEIVED`, `SERVER_REWARD_CONFIRMED`), `+isAdsControlSuppressionActive`, `+labelForAdEventState:`, and `-recordAdEventState:detail:` in `Source/AdsEntitlementService.h/.m` backed by `atomic_bool gAdsControlSuppressionActive`.
- Added Objective-C runtime swizzles in `Source/Il2CppRuntimeBridge.m` (`installAdMobSuppressionHooksIfNeeded`):
  - `GADInterstitialAd presentFromRootViewController:` -> `adscontrol_gadInterstitialPresent`: when Test Mode suppression is active, logs `AD_SUPPRESSED_BY_TEST_MODE`, notifies `fullScreenContentDelegate` (`adDidDismissFullScreenContent:`) if implemented, and calls `-[Il2CppRuntimeBridge invokeInterstitialHideCallbackIfSafe]` (`AdsManager.InterstitialAdsHideCallback`) so `UtilityUI.ShowLoadingWaiting(true)` does not hang.
  - `GADBannerView didMoveToWindow` -> `adscontrol_gadBannerDidMoveToWindow`: hides banner views (`self.hidden = YES`) when suppression is active.
- Added `-[Il2CppRuntimeBridge applyAdsControlTestSuppressionWithEnabled:]` to toggle `endMatchAdSetting.isAllowToShowInterstitialAds` (preserving/restoring original value) and invoke `AdsManager.HideBannerAds` when enabled, armed on launch/foreground/toggle in `Source/AdsControlLifecycle.m` and `Source/AdsEntitlementService.m`.
- Does **not** spoof official `RemoveAds` entitlement or fake server-side Rewarded Ad confirmations.

### Verification Status
- **STATICALLY VERIFIED:** Field chain, callbacks, and Objective-C swizzles verified by `static_audit.py`.
- **UNIT TEST VERIFIED:** `test_2_ads_bypass_success_flow_and_sdk_swizzle` passed.
- **BUILD VERIFIED:** Compiled in Run `#99` (`c7175bd`).
- **DEVICE RUNTIME VERIFIED:** `UNVERIFIED` (requires physical iPhone match-end / banner / rewarded-ad test).

---

## 3. Remove 1st-Night Curtain

### Root Cause (Static Binary & Metadata Analysis)
- `InGameDataAdmin.lsPlayerController` (`0x58`) is a C# array (`PlayerController[]`), **not** `System.Collections.Generic.List<PlayerController>`. Reading `_items` and `_size` always returned `NULL` / `0` (`ROSTER_EMPTY`).
- The previous stage guard (`stage != 3`) also rejected `RolePick` (`stage == 2`), preventing pre-curtain or early-stage execution.

### Implemented Fix
- Updated `-[Il2CppRuntimeBridge applyFirstNightCurtainRemovalWithEnabled:updatedCount:diagnosticDetail:]` in `Source/Il2CppRuntimeBridge.m` to treat `lsPlayerController` directly as `Il2CppArray *` using `p_array_length((Il2CppArray *)listObj)` and `p_array_object_header_size()`.
- Widened the stage guard to `stage < 2 || stage > 7`.
- Reduced the curtain watch interval in `Source/MiscManager.m` from `1.0s` to `0.5s` (`0.5 * NSEC_PER_SEC`) for responsive pre-match and mid-curtain ON toggling.

### Verification Status
- **STATICALLY VERIFIED:** `PlayerController[]` layout and stage bounds verified by `static_audit.py`.
- **UNIT TEST VERIFIED:** `test_3_remove_first_night_curtain_array_fix_and_stages` passed.
- **BUILD VERIFIED:** Compiled in Run `#99` (`c7175bd`).
- **DEVICE RUNTIME VERIFIED:** `UNVERIFIED` (requires physical iPhone match test with toggle ON pre-match and mid-curtain).

---

## Build Fixes Applied After `6756d23`
1. `66a5eb3` (`Source/Il2CppRuntimeBridge.m`): Added `- (void)invokeVoidMethod:(const char *)methodName onObject:(Il2CppObject *)obj ofClass:(Il2CppClass *)klass;` to `@interface Il2CppRuntimeBridge ()` so calls in `applyAdsControlTestSuppressionWithEnabled:` and `invokeInterstitialHideCallbackIfSafe` are visible under `-fobjc-arc`.
2. `c7175bd` (`Source/AdsControlLifecycle.m`, `Source/AdsEntitlementService.m`): Added missing `#import "Il2CppRuntimeBridge.h"` in `AdsControlLifecycle.m` and added `default: return @"AD_UNKNOWN";` in `+[AdsEntitlementService labelForAdEventState:]`.
