# ADS RUNTIME ROOT CAUSE
**Code Commit:** `7b52ad1` | **CI Run:** `48124337794`

## 1. Root Cause
- `AdsEntitlementService.m` trước đây chỉ dùng `NWPathMonitor` kiểm tra mạng rồi trả cứng `AdsEntitlementErrorNoServerBridge` (`Actual Status: Unavailable`), không kiểm tra `DataAdmin` và `Helios.Ads.AdsManager` trong `UnityFramework`.

## 2. Evidence from Original IPA (`global-metadata.dat`)
- `DataAdmin` (`Type[1161]`): `IsAllowShowInterstitialAds()` kiểm tra cờ cho phép hiển thị quảng cáo từ PlayFab (`PlayFabCustomDataKey.RemoveAds`).
- `Helios.Ads.AdsManager` (`Type[7679]`): `IsAdsAvailable()` báo trạng thái SDK quảng cáo đã tải hay chưa.

## 3. Fix Implemented
- `Source/Il2CppRuntimeBridge.m` (`captureLiveAdsDiagnostics`) + `Source/AdsEntitlementService.m`: đọc read-only `DataAdmin.IsAllowShowInterstitialAds()` và `Helios.Ads.AdsManager.IsAdsAvailable()` để hiển thị chính xác `Ads Active` / `Remove Ads Active` và trạng thái SDK sẵn sàng hay không (không giả mạo `RemoveAds`).
