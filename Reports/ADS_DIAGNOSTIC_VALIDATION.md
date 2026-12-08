# Ads Diagnostic Validation (`Helios.Ads.AdsManager` & `DataAdmin`)

## 1. Extracted Binary & Metadata Definitions

| Component (`Namespace`, `TypeDefIndex`) | Member | Verified Definition / RVA |
|---|---|---|
| `DataAdmin` (`""`, `1161`) | `IsAllowShowInterstitialAds()` | `public bool IsAllowShowInterstitialAds()` — RVA `0x59D78E0` (0 parameters) |
| `Helios.Ads.AdType` (`Helios.Ads`, `7667`) | Enum (`int32`) | `BANNER = 0`, `REWARD_VIDEO = 1`, `INTERSTITIAL = 2` |
| `Helios.Ads.AdsManager` (`Helios.Ads`, `7679`) | `IsAdsAvailable(AdType)` | `public bool IsAdsAvailable(AdType adType)` — RVA `0x59BA8D4` (1 parameter: `AdType`) |
| `EndMatchAdSetting` (`""`, `1071`) | Fields | `isAllowToShowInterstitialAds` (`0x10`), `timeDelayBeforeShowAds` (`0x14`), `minLevelToShowAds` (`0x18`), `minTotalMatchToShowAds` (`0x1C`), `maxVipLevelToShowAds` (`0x20`), `matchCountPerAds` (`0x24`), `isAllowShowAdsToPremiumMonthlyCardUser` (`0x28`) |
| `Helios.Ads.IAdsService` (`Helios.Ads`, `7702`) | Lifecycle Callbacks | `OnShowAdsError`, `OnBannerAdsLoaded`, `OnVideoAdsShow`, `OnVideoAdsHide`, `OnVideoAdsStarted`, `OnVideoAdsEnded`, `OnInterstitialAdsShow`, `OnInterstitialAdsHide` |

## 2. Root Cause & Fix in Read-Only Diagnostics

- **Previous Bug:** `Il2CppRuntimeBridge.m` invoked `IsAdsAvailable` using `argsCount = 0`, which failed to resolve `public bool IsAdsAvailable(AdType adType)` (`RVA 0x59BA8D4`, `1` parameter), causing `adsAvailable` to always read `NO`.
- **Fix Applied:** Added `invokeBoolMethod:onObject:ofClass:withInt32Arg:fallback:` (`il2cpp_class_get_method_from_name(adsMgrClass, "IsAdsAvailable", 1)`) passing `&adType` for `REWARD_VIDEO (1)` and `INTERSTITIAL (2)`.
- **Entitlement Integrity:** `AdsEntitlementService.m` remains strictly read-only:
  - `DataAdmin.IsAllowShowInterstitialAds() == YES` -> `AdsEntitlementStateInactive` (`Real entitlement: Ads Active`)
  - `DataAdmin.IsAllowShowInterstitialAds() == NO` -> `AdsEntitlementStateActive` (`Real entitlement: Remove Ads Active`)
  - `AdsManager.IsAdsAvailable(AdType)` -> reports real SDK readiness (`SDK Ad Ready` vs `SDK Ad Idle`), never spoofing Remove Ads or bypassing purchase/ad entitlements.
