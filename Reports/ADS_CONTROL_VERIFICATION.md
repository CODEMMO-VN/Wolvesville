# Ads Control — Verification Report

- **Source Files:** `Source/Il2CppRuntimeBridge.h/.m`, `Source/AdsEntitlementService.m`, `Source/AdsStatusPresenter.m`, `Source/AdsControlPanel.m`.
- **Verified Mappings (`VERIFIED_BINARY`):**
  - `DataAdmin.IsAllowShowInterstitialAds()` (`TypeDefIndex 1161`, RVA `0x59D78E0`, `0` args) — composite interstitial policy (`EndMatchAdSetting` + `RemoveAds`).
  - `Helios.Ads.AdsManager.IsAdsAvailable(AdType)` (`7679`, RVA `0x59BA8D4`, `1` arg `AdType`: `BANNER=0`, `REWARD_VIDEO=1`, `INTERSTITIAL=2`).
  - `Helios.Ads.AdsService._lifecycle` (`7698` -> `AdLoadLifecycle` `7659`: `get_IsInitialized()` `0x59B6310`, `_loadInFlight` `0x20`).
- **Diagnostic Fixes (`FIXED_AND_RETESTED`):** `IsAllowShowInterstitialAds == NO` is never labeled `Remove Ads Active`; `AdsControlPanel.m` displays `Official RemoveAds: <State> (Module: ON/OFF)`, separating module toggle, SDK init/loading/idle/ready, interstitial policy, and store-managed `RemoveAds`.
- **On-Device Post-Fix Capture (`BLOCKED`):** Requires physical iPhone run.
