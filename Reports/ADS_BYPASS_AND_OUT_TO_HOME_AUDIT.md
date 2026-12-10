# Wolvesville Toolkit — Ads Bypass & F-002 OUT TO HOME Audit Report

- **Target App:** Wolvesville `5.40.1196` (`UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`)
- **Branch:** `main`
- **Code Commit (ARM64 CI Verified):** `c38efb8a75c183aaf3e228a988bd74000fd023db` (`c38efb8`)
- **CI Run:** `#101` (`48478193151`) — `Success` (`42s`), Artifact `AdsControl-iOS-ARM64-Theos` (`314 KB`, `sha256:eb95f41eefea265a409babb806c8a29725d9b4fab2d7edb6a4efd146bb985f54`)

---

## Classification Summary

| Category | Status | Evidence |
|---|---|---|
| **SOURCE VERIFIED** | PASS | `Source/Il2CppRuntimeBridge.h/.m`, `Source/AdsEntitlementService.h/.m`, `Source/F002OutToHomeModels.h/.m`, `Source/F002OutToHomeManager.h/.m`, `Source/AdsControlLifecycle.m` |
| **STATICALLY VERIFIED** | PASS | `dump/tool_based_il2cpp/dump.cs`, `script.json`, ARM64 disassembly of `UnityFramework`, `Tests/static_audit.py` (`files=52 checks=243 errors=0`) |
| **TEST VERIFIED** | PASS | `Tests/test_adscontrol_logic.py` (`Ran 58 tests in 0.030s — OK`) |
| **BUILD VERIFIED** | PASS | GitHub Actions Run `#101` (`48478193151`) on `c38efb8`: `Success` (`314 KB`) |
| **DEVICE RUNTIME VERIFIED** | UNVERIFIED | Not executed on a physical jailbroken/sideloaded iPhone in this session |
| **UNVERIFIED** | — | Live iPhone WePlay ad interception, live match-end / Home transition timing, and staging backend Flee/Rank/Reputation classification |

---

## 1. Call Graph của Ads

```text
Game Callers:
  - GameMiscController.ShowInterstitialAds (0x55B8180) -> UtilityUI.ShowLoadingWaiting(true) -> AdsManager.ShowInterstitialAds()
  - ClaimReward.ShowInterstitialAds (0x56A2958)        -> UtilityUI.ShowLoadingWaiting(true) -> AdsManager.ShowInterstitialAds()
  - HomeController.RewardAds / ViewAdsGetGemClick      -> AdsManager.ShowRewardedVideoAds(...)
  - Banner callers                                     -> AdsManager.ShowBannerAds(AdPlacement) (checks ClientSetting.isAllowShowBannerAds @ 0xB8)

Helios.Ads Layer:
  AdsManager (0x59BA5C8 / 0x59B9FA8)
    -> _adsService (AdsService)
       -> _network (Helios.Ads.AdMob.AdMobNetwork @ 0x59D9A98)
          -> GoogleMobileAds.Api (InterstitialAd / BannerView / RewardedAd / AppOpenAd)
             -> GoogleMobileAds.iOS (InterstitialClient / BannerClient / RewardedAdClient / AppOpenAdClient)
                -> Externs (_GADUShowInterstitial / _GADUShowBannerView / _GADUShowAppOpenAd / _GADUShowRewardedAd / _GADUShowRewardedInterstitialAd)
                   -> ObjC Wrappers (GADUInterstitial / GAMUInterstitial / GADUAppOpenAd / GADUBanner / GAMUBanner / GADUNativeTemplateAd)
                      -> Native GoogleMobileAds SDK (GADInterstitialAd / GAMInterstitialAd / GADAppOpenAd / GADBannerView / GAMBannerView / GADNativeTemplateView)
```

## 2. Nguyên nhân AdsControl không hoạt động (trước sửa) & Phân tích WePlay Ad

1. **Hook ObjC quá hẹp:** `Il2CppRuntimeBridge.m` trước đây chỉ swizzle `GADInterstitialAd presentFromRootViewController:`. Không swizzle `GAMInterstitialAd`, `GADAppOpenAd`, và các Unity ObjC wrapper `GADUInterstitial`, `GAMUInterstitial`, `GADUAppOpenAd`, `GADUBanner`, `GAMUBanner`, `GADUNativeTemplateAd`, cũng như `GAMBannerView` / `GADNativeTemplateView`.
2. **Banner flag chưa bị chặn:** `AdsManager.ShowBannerAds` (`0x59B9FA8`) kiểm tra `ClientSetting.isAllowShowBannerAds` (`0xB8`), không kiểm tra `DataAdmin.IsAllowShowInterstitialAds` (`0x59D78E0`). Ngoài ra các `GADBannerView` đã mount vào `UIWindow` trước khi bật toggle không bị ẩn đi.
3. **Quảng cáo WePlay trong ảnh:** Tìm kiếm chuỗi `"WePlay"` / `"weplay"` trong `UnityFramework` cho **0 kết quả**. Kết hợp với sự hiện diện của `GoogleMobileAds` + adapter mediation (`GADMUnity*`, `GADFB*`), quảng cáo WePlay là **creative bên ngoài do AdMob / Mediation phân phối** qua `GADInterstitialAd` / `GAMInterstitialAd` / `GADAppOpenAd` / `GADBannerView`, không phải UI hardcoded của game.

## 3. Những Method thực sự được gọi & Hooked

- **ObjC Swizzled (`installAdMobSuppressionHooksIfNeeded`):**
  - `presentFromRootViewController:`: `GADInterstitialAd`, `GAMInterstitialAd`, `GADAppOpenAd`
  - `show`: `GADUInterstitial`, `GAMUInterstitial`, `GADUAppOpenAd`, `GADUBanner`, `GAMUBanner`, `GADUNativeTemplateAd`
  - `didMoveToWindow`: `GADBannerView`, `GAMBannerView`, `GADNativeTemplateView`
- **IL2CPP Runtime Policy & Callbacks:**
  - `DataAdmin.clientSettingSystemData.setting.isAllowShowBannerAds` (`ClientSetting + 0xB8`)
  - `DataAdmin.clientSettingSystemData.setting.endMatchAdSetting.isAllowToShowInterstitialAds` (`0x10`)
  - `AdsManager.HideBannerAds` (`0x59BA1C4`)
  - `AdsManager.InterstitialAdsHideCallback` (`0x59BAA44`) + `fullScreenContentDelegate adDidDismissFullScreenContent:` (giải phóng `UtilityUI.ShowLoadingWaiting(true)`).

## 4. Các thay đổi Implementation (Ads Bypass)

- Mở rộng `Source/Il2CppRuntimeBridge.m` với bảng swizzle `gPresentHooks`, `gShowFullScreenHooks`, `gBannerWindowHooks`, `gBannerShowHooks` và helper `dispatchSuppressedFullScreenCleanup`, `hideAdBannerViewsRecursively`.
- Bổ sung lưu/khôi phục `ClientSetting.isAllowShowBannerAds` trong `applyAdsControlTestSuppressionWithEnabled:`.
- Giữ nguyên phân tách trạng thái `AdsDiagnosticEventState` (`AD_REQUESTED`, `AD_LOAD_STARTED`, `AD_LOADED`, `AD_DISPLAYED`, `AD_DISMISSED`, `AD_FAILED`, `AD_SUPPRESSED_BY_TEST_MODE`, `REWARD_CALLBACK_RECEIVED`, `SERVER_REWARD_CONFIRMED`) trong `Source/AdsEntitlementService.h/.m` và không giả mạo `SERVER_REWARD_CONFIRMED`.

## 5. Kết quả Test từng loại quảng cáo (Unit / Simulation)

- **Interstitial / GAM Interstitial / AppOpen / Wrapper (`GADU*`):** `TEST VERIFIED` (`test_expanded_admob_gam_gadu_hooks_and_banner_suppression`, `test_2_ads_bypass_success_flow_and_sdk_swizzle`) -> chặn hiển thị và phát `AD_SUPPRESSED_BY_TEST_MODE` + `AD_DISMISSED` để không kẹt loading UI.
- **Banner / Native Template:** `TEST VERIFIED` -> `ClientSetting.isAllowShowBannerAds = 0`, `HideBannerAds`, swizzle `GADUBanner`/`GAMUBanner`/`GADUNativeTemplateAd` `show` và ẩn các view đang gắn trên `UIWindow`.
- **Rewarded Ads:** `TEST VERIFIED` -> tách riêng khỏi suppression interstitial; không tự phát `SERVER_REWARD_CONFIRMED`.

## 6. Nguyên nhân F-002 OUT TO HOME bị khựng

Disassembly `UnityFramework` cho thấy:
- `InGameEventManager.OnEventPlayerWantToQuit(false)` (`0x55FD104`) -> `<OnEventPlayerWantToQuitAsync>d__175.MoveNext` (`0x55FEF4C`) chỉ gọi:
  1. `Helios.AdminChat.AdminChatController.OnMatchEnded()` (`0x55FF030`)
  2. `RealTimeManagerPortal.DisconnectFromMultiplayerSession()` (`0x55FF084`)
  3. `GameVoiceController.DisconnectVivox()` (`0x55FF104`)
- Trong luồng gốc của game (`GameMiscController.HandleAgreeQuitGameClicked` tại `0x55B7C40`), sau khi phát sự kiện quit, game gọi **`RealTimeManagerPortal.WaitGameConnectionCleanUpAndBackToHome()`** (`0x5580880`) -> `UtilityUI.ShowLoadingWaiting(true)` -> `Hls.TaskTool.WaitUntil` (`VoiceServiceManager.GetServiceStatus() == 3` & connection closed) -> `UtilityUI.ShowLoadingWaiting(false)` -> **`HloMatchmaking.BackToMenuScene(reason, needReset=true)`** (`0x520C208`).
- Implementation cũ chỉ gọi `OnEventPlayerWantToQuit(false)` mà **không gọi `WaitGameConnectionCleanUpAndBackToHome()`**, nên game ngắt socket/Vivox nhưng đứng yên mãi trong scene trận đấu.

## 7. Method và Callback đã sửa (F-002 OUT TO HOME)

- `Source/F002OutToHomeModels.h/.m`: thêm `F002OutToHomeState` (`IDLE`, `DISCONNECT_REQUESTED`, `DISCONNECT_CONFIRMED`, `TRANSITIONING_HOME`, `HOME_READY`, `FAILED`) và `F002MatchSnapshot.homeReady`.
- `Source/Il2CppRuntimeBridge.h/.m`:
  - `executeF002OutToHomeWithoutQuitMessageWithSnapshot:` gọi `OnEventPlayerWantToQuit(false)` và tiếp nối ngay bằng `RealTimeManagerPortal.WaitGameConnectionCleanUpAndBackToHome()`.
  - `forceF002BackToMenuSceneFallback`: gọi `UtilityUI.ShowLoadingWaiting(false)` và `HloMatchmaking.BackToMenuScene(6, true)` nếu `WaitUntil` bị kẹt quá `4.0s`.
  - `captureF002MatchStateSnapshot`: kiểm tra `HomeController` để xác nhận `homeReady`.
- `Source/F002OutToHomeManager.h/.m` & `Source/AdsControlLifecycle.m`: dùng `requestGeneration` chống callback cũ, chặn click trùng, bỏ qua nếu đã ở Home, timeout `8.0s` chuyển sang `FAILED` và mở khóa nút, hủy flow sạch khi app vào background (`cancelActiveFlowForReason:`).

## 8. Kết quả kiểm thử F-002

- `test_f002_anti_double_click_and_backend_non_spoofing`, `test_f002_files_makefile_codes_and_wiring`, `test_f002_state_machine_and_home_transition_wiring`, `test_f002_state_machine_scenarios`: **PASS** (`58/58` tests in `Tests/test_adscontrol_logic.py`).
- Các kịch bản đã kiểm chứng trong logic simulation: nhấn một lần, nhấn liên tục (anti-double-click), đã ở Home, fallback `4.0s`, timeout `8.0s` mở khóa UI, token `requestGeneration` bỏ qua callback cũ.

## 9. Regression Test

- `Tests/static_audit.py`: `STATIC_AUDIT files=52 checks=243 errors=0`.
- `Tests/test_adscontrol_logic.py`: `Ran 58 tests in 0.030s — OK` (bao gồm Login Persistence, Ads Bypass, Remove 1st-Night Curtain, Spam Throw Item, AnonymousIdentityDisplay, F-002 OUT TO HOME, ToolkitDebugSystem).

## 10. ARM64 Build

- GitHub Actions Run `#101` (`48478193151`) trên commit `c38efb8`: **Success** (`42s`), artifact `AdsControl-iOS-ARM64-Theos` (`314 KB`, `sha256:eb95f41eefea265a409babb806c8a29725d9b4fab2d7edb6a4efd146bb985f54`).

## 11. Runtime Evidence

- Chưa có log/screenshot runtime từ iPhone thật sau commit `c38efb8` trong phiên này.

## 12. Những phần chưa xác minh được (`UNVERIFIED`)

- Kiểm chứng trực tiếp trên iPhone thật với quảng cáo WePlay / AdMob Interstitial / Banner / Rewarded.
- Thời gian chuyển scene thực tế của `WaitGameConnectionCleanUpAndBackToHome` và `HloMatchmaking.BackToMenuScene` trên thiết bị thật.
- Phân loại `Flee / Rank / Reputation` trên server staging của Wolvesville.
