# PHASE D — CODE QUALITY REPORT (`CODE_QUALITY_REPORT.md`)
- **Trạng thái:** `Static Reviewed` (`Static Checks Passed` sau khi sửa 6 lỗi thực tế)

## Các lỗi thực tế đã phát hiện khi đọc code & đã sửa
1. **iOS < 13 Crash Risk (`AdsControlLifecycle.m::findActiveKeyWindow`):** Trước đây gọi `connectedScenes` không có `@available(iOS 13.0, *)`, trong khi `Info.plist` có `MinimumOSVersion = 10.0`. **Đã sửa:** thêm `@available(iOS 13.0, *)` + fallback `keyWindow`.
2. **Panel không reclamp khi xoay màn hình (`AdsControlLifecycle.m` & `AdsControlPanel.m`):** `handleOrientationChanged` trước đây chỉ reclamp launcher, bỏ sót `activePanel`. **Đã sửa:** thêm `reclampToSafeArea` cho `AdsControlPanel` và hook `layoutSubviews` / `safeAreaInsetsDidChange` trong `AdsControlOverlayContainerView`.
3. **Panel tràn chiều cao ở chế độ Landscape (`AdsControlPanel.m`):** Trước đây cố định `height = 372.0`. **Đã sửa:** đổi thành `MIN(352.0, MAX(220.0, CGRectGetHeight(bounds) - 24.0))`.
4. **Nút Minimize trùng hoàn toàn với Close & `setCompactDimmed:` bị bỏ không (`AdsControlLifecycle.m`):** **Đã sửa:** Minimize gọi `closePanel` kèm `[weakSelf.launcher setCompactDimmed:YES]`; khi mở lại gọi `setCompactDimmed:NO`.
5. **Thiếu `@available(iOS 12.0, *)` và risk gọi kép `nw_path_monitor` (`AdsEntitlementService.m`):** **Đã sửa:** bọc `@available(iOS 12.0, *)` và thêm `__block BOOL handled = NO` chống gọi completion 2 lần.
6. **Không hiển thị trạng thái `Checking` ngay khi bấm Refresh (`AdsControlLifecycle.m::refreshEntitlement`):** **Đã sửa:** gọi `renderWithPresenter:entitlementService:` ngay lập tức trước khi async callback hoàn tất.

## Kiểm tra bộ nhớ & thread safety
- Tất cả block trong `AdsControlLifecycle.m` và `AdsEntitlementService.m` đều dùng `__weak typeof(self)` + `__strong`.
- `dealloc` trong `AdsControlLifecycle.m` gọi `[[NSNotificationCenter defaultCenter] removeObserver:self]`.
- Toàn bộ cập nhật UI đều chạy trên `dispatch_get_main_queue()`.
