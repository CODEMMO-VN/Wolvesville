# PHASE A — SOURCE AUDIT (`SOURCE_AUDIT.md`)
- **Trạng thái:** `Static Reviewed` (17/17 file trong `Source/` đã được đọc và kiểm tra trực tiếp)
- **Phạm vi kiểm tra:**
  1. `AdsControlEntry.mm` (8 dòng): `__attribute__((constructor))` gọi `[[AdsControlLifecycle sharedInstance] startIfTargetApplication]` trong `@autoreleasepool`.
  2. `AdsControlLifecycle.h/.m`: Guard `com.Heallios.WerewolvesVoiceOnline`, singleton `dispatch_once`, pass-through `hitTest:`, `layoutSubviews`/`safeAreaInsetsDidChange`, `dealloc` gỡ observer, `@available(iOS 13.0, *)` + fallback `keyWindow`.
  3. `AdsOverlayTheme.h/.m`: 10 màu Dark Glass (`#0D1119`, `#161D2A`, `#00E5FF`, `#F5C451`, v.v.).
  4. `AdsFloatingLauncher.h/.m`: `48x48 pt`, `CAShapeLayer` border & vector shield/slider glyph (không emoji), `setCompactDimmed:`.
  5. `AdsFloatingDragHandler.h/.m`: `UIPanGestureRecognizer` + `UITapGestureRecognizer` (`requireGestureRecognizerToFail:pan`), clamp theo `safeAreaInsets`.
  6. `AdsFloatingPositionStore.h/.m`: `NSUserDefaults` normalized `[0..1]`, `AdsControlSettings` (`launcherVisible`).
  7. `AdsEntitlementService.h/.m`: `@available(iOS 12.0, *)` `nw_path_monitor_t`, guard `__block BOOL handled` chống gọi trùng completion, trả `Unavailable` trung thực thay vì giả mạo `Active`.
  8. `AdsStatusPresenter.h/.m`: Mô hình hóa `currentAdStatus`, `interstitialStatus`, `rewardedStatus`, `lastUpdatedString`.
  9. `AdsControlPanel.h/.m`: Dark Glass `ADS CONTROL PANEL`, 3 khu vực (`ADVERTISING STATUS`, `REMOVE ADS`, `TOOLS`), clamp kích thước theo màn hình nhỏ (`MIN(292, W-24)` x `MIN(352, H-24)`), `reclampToSafeArea`, kéo header.
- **Vấn đề chưa thể xác minh tĩnh:** Biên dịch thực tế với `clang++` + `iPhoneOS.sdk` (xem `BUILD_VALIDATION.md`).
