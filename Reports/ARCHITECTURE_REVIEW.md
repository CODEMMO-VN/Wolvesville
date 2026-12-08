# PHASE B — ARCHITECTURE REVIEW (`ARCHITECTURE_REVIEW.md`)
- **Trạng thái:** `Static Reviewed`
- **Đánh giá tính độc lập:**
  - `AdsControl` chạy hoàn toàn trong không gian UIKit (`UIWindow` active của `com.Heallios.WerewolvesVoiceOnline`), không sử dụng CydiaSubstrate/ElleKit và không gọi trực tiếp hàm IL2CPP nội bộ của `UnityFramework`.
  - Vùng ngoài launcher và panel trả `nil` trong `AdsControlOverlayContainerView::hitTest:withEvent:`, đảm bảo toàn bộ touch game Unity đi qua bình thường.
- **Giao tiếp giữa các thành phần:**
  - `AdsControlLifecycle` giữ vai trò coordinator duy nhất, gắn `AdsFloatingLauncher`, `AdsFloatingDragHandler`, `AdsControlPanel`, `AdsEntitlementService` và `AdsStatusPresenter` bằng `__weak typeof(self)` để tránh retain cycle.
- **Điểm giới hạn kiến trúc đã xác định:**
  - Vì không hook IL2CPP `DataAdmin::IsAllowShowInterstitialAds` hay `AdsManager`, trạng thái `Remove Ads` và `Ad Status` trong bản dylib độc lập chỉ phản ánh trạng thái mạng và chỉ dẫn người dùng đến luồng mua chính thức (`Unavailable` thay vì tự suy đoán `Active`). Muốn đọc trực tiếp `DataAdmin` cần tích hợp bản Unity C# vào source project gốc.
