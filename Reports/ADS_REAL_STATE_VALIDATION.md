# Ads Control — Real State Validation & Diagnostic Audit

## 1. Interpretation of the Observed iPhone Runtime Output

The iPhone screenshot reported:
- `Ads Control: ON`
- `Actual Status: Active`
- `SDK Ad Idle` (`AdsManager.IsAdsAvailable = NO`)
- `Remove Ads entitlement: Active` (`IsAllowShowInterstitialAds = NO`)
- `DataAdmin = YES`, `AdsManager = YES`

**Conclusion:** Those values **do not** prove that advertising was disabled by `Ads Control`, nor do they prove an official `Remove Ads` purchase is active.

## 2. Traced State Sources in `Làng Sói-5.40.1196.ipa`

| State / Metric | Source Class (`TypeDefIndex`) | Member / Field / Method (RVA / Offset) | Actual Meaning |
|---|---|---|---|
| Interstitial Policy | `DataAdmin` (`1161`) | `IsAllowShowInterstitialAds()` (`0x59D78E0`, `0` args) | Combined gate checking `EndMatchAdSetting` (`isAllowToShowInterstitialAds` `0x10`, `minLevelToShowAds` `0x18`, `minTotalMatchToShowAds` `0x1C`, `maxVipLevelToShowAds` `0x20`, `matchCountPerAds` `0x24`, `isAllowShowAdsToPremiumMonthlyCardUser` `0x28`) **and** `RemoveAds` (`PlayFabCustomDataKey.RemoveAds = "removeAds"`, `711`). Returning `NO` does **not** isolate `RemoveAds`. |
| Ad Readiness | `Helios.Ads.AdsManager` (`7679`) | `IsAdsAvailable(AdType)` (`0x59BA8D4`, `AdType`: `BANNER=0`, `REWARD_VIDEO=1`, `INTERSTITIAL=2`) | Queries `AdsService.IsAdsAvailable(AdType)` (`0x59BB9E0`). `NO` means no cached ad is currently ready in that slot; it does **not** mean the SDK is disabled. |
| SDK Init & Loading | `Helios.Ads.AdsService` (`7698`) -> `AdLoadLifecycle` (`7659`) | `AdsManager._adsService` (`0x28`) -> `_lifecycle` (`0x28`) -> `get_IsInitialized()` (`0x59B6310`) & `_loadInFlight` (`0x20`, `bool[]`) | Distinguishes `Not Initialized` vs `Initialized | Loading Ad` vs `Initialized | Idle (No Cached Ad)` vs `Initialized | Ad Ready`. |
| Ad Lifecycle Callbacks | `Helios.Ads.IAdsService` (`7702`) | `OnShowAdsError`, `OnBannerAdsLoaded`, `OnVideoAdsShow`, `OnVideoAdsHide`, `OnVideoAdsStarted`, `OnVideoAdsEnded`, `OnInterstitialAdsShow`, `OnInterstitialAdsHide` | Event hooks wired in `AdsManager.SetupListener()` (`0x59B950C`). |
| Match-End Policy | `ClientSetting` (`1095`) -> `EndMatchAdSetting` (`1071`) | `endMatchAdSetting` (`0x158`) | Server-delivered client setting governing post-match interstitial eligibility. |

## 3. Misleading Labels Fixed

1. **Removed false `Remove Ads Active` inference:** `AdsEntitlementService.m` previously mapped `IsAllowShowInterstitialAds == NO` to `AdsEntitlementStateActive` (`"Real entitlement: Remove Ads Active"`). Fixed to report `AdsEntitlementStateUnavailable` (`"Interstitial Policy: Suppressed (RemoveAds Unverified / Gate Active)"`), while `IsAllowShowInterstitialAds == YES` reports `AdsEntitlementStateInactive` (`"Interstitial Policy: Allowed (Official RemoveAds: Inactive)"`).
2. **Separated Module Toggle from Official Entitlement:** `AdsControlPanel.m` now renders `Official RemoveAds: <State> (Module: ON/OFF)` instead of `Actual Status: Active`.
3. **Separated SDK Initialization / Loading / Idle / Ready:** `Il2CppRuntimeBridge.m` now inspects `AdsManager._adsService._lifecycle` (`get_IsInitialized()`, `_loadInFlight`) so `AdsEntitlementService.m` distinguishes `Not Instantiated`, `Not Initialized`, `Initialized | Loading Ad`, `Initialized | Idle (No Cached Ad)`, and `Initialized | Ad Ready`.

## 4. Test Results & Remaining Limitations

- **Static Audit (`Tests/static_audit.py`):** `STATIC_AUDIT files=62 checks=271 errors=0`
- **Unit & Integration Logic Tests (`Tests/test_adscontrol_logic.py`):** `Ran 37 tests` (verifies `IsAllowShowInterstitialAds == NO` is never labeled `Remove Ads Active`, `sdkInitialized`/`adLoading`/`adsAvailable` separation, and `AdsControlPanel` label formatting).
- **CI ARM64 Build:** Verified via GitHub Actions `Build AdsControl iOS (ARM64)`.
- **Remaining Limitations (`NOT TESTED` on physical device after this edit):**
  - Verifying an explicit `removeAds` PlayFab CustomData key still requires PlayFab server/store inspection (`DataAdmin.IsAllowShowInterstitialAds` is a composite policy gate).
  - Post-fix on-device iPhone observation of `SdkInit` / `Loading` / `PolicyAllow` flags has not yet been captured.
