# Ads Control — Forensic Audit (`5.40.1196`)

- **Commit:** `02ee0e03bc357a44bdca6a3b65daf01ad3199f55` | **UnityFramework UUID:** `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`
- **Verified Targets:** `DataAdmin.IsAllowShowInterstitialAds()` (`0x06000fe4`, `0x59D78E0`), `Helios.Ads.AdsManager.IsAdsAvailable(AdType)` (`0x06007b4b`, `0x59BA8D4`), `AdLoadLifecycle.get_IsInitialized()` (`0x06007b15`, `0x59B6310`), `AdsManager._adsService` (`0x28`), `AdsService._lifecycle` (`0x28`), `AdLoadLifecycle._loadInFlight` (`0x20`).
- **Diagnostic Integrity (`VERIFIED_STATIC`):** `AdsEntitlementService.m` & `AdsControlPanel.m` separate `Module: ON/OFF`, `SDK Init / Loading / Idle / Ready`, `Interstitial Policy: Allowed / Suppressed`, and `Official RemoveAds: Store/Server-Managed`. Never fabricates purchases (`PHYSICAL_DEVICE_VERIFICATION = BLOCKED`).
