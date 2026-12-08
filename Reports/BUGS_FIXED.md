# BUGS FIXED — `AdsControl` (`Source/`)

1. **`AdsControlLifecycle.m` — `findActiveKeyWindow`:** Thiếu `@available(iOS 13.0, *)` khi gọi `connectedScenes` (gây crash trên iOS < 13). Đã bọc `@available(iOS 13.0, *)` và thêm fallback `keyWindow`.
2. **`AdsControlLifecycle.m` & `AdsControlPanel.m` — `reclampToSafeArea`:** Panel không tự reclamp khi xoay màn hình. Đã thêm `reclampToSafeArea` cho panel và lắng nghe `layoutSubviews` / `safeAreaInsetsDidChange`.
3. **`AdsControlPanel.m` — `initWithContainerBounds:` & `UIScrollView`:** Chiều cao cố định `372.0` gây tràn màn hình landscape. Đã đổi sang `MIN(352.0, MAX(220.0, H - 24.0))` và bọc thân panel trong `UIScrollView`.
4. **`AdsControlPanel.m` — `gestureRecognizer:shouldReceiveTouch:`:** Header pan có thể xung đột nhẹ với nút `Minimize`/`Close`. Đã thêm `<UIGestureRecognizerDelegate>` bỏ qua `UIControl` và đặt `cancelsTouchesInView = NO`.
5. **`AdsControlPanel.m`, `AdsFloatingDragHandler.m`, `AdsFloatingLauncher.m` — Animation weak capture & interruption:** Đã dùng `__weak typeof(self) weakSelf` trong tất cả block animation và thêm `UIViewAnimationOptionBeginFromCurrentState`.
6. **`AdsEntitlementService.h/.m` — Timeout, ErrorCode & Refresh Lock:** Đã thêm `isChecking` chống gọi trùng, `AdsEntitlementErrorCode`, timeout `5.0s`, `__block BOOL handled`, và `@available(iOS 12.0, *)`.
7. **`AdsStatusPresenter.m` — `refreshTimestamp`:** Đã cache `NSDateFormatter` bằng `dispatch_once` để tránh cấp phát lặp lại.
8. **`AdsControlLifecycle.m` — Minimize & Checking UI:** `Minimize` giờ gọi `[launcher setCompactDimmed:YES]`; `refreshEntitlement` render `Checking` ngay lập tức.
