# PHASE C — UI IMPLEMENTATION REVIEW (`UI_REVIEW.md`)
- **Trạng thái:** `Static Reviewed` (Chưa `Device Tested` trên iPhone)
- **Kiểm tra từng thành phần:**
  - **Floating Launcher (`48pt`):** Nền `#0F141E` (94% alpha), viền cyan `#00E5FF`, shadow mờ, vector glyph vẽ bằng `UIBezierPath` (0 emoji). Hỗ trợ `setCompactDimmed:` khi người dùng bấm Minimize.
  - **Drag Handler & Position Persistence:** Phân biệt click vs drag bằng `requireGestureRecognizerToFail:pan`, lưu tọa độ chuẩn hóa `[0..1]` vào `NSUserDefaults`.
  - **Safe Area & Adaptive Layout:** `AdsControlOverlayContainerView` lắng nghe cả `layoutSubviews` và `safeAreaInsetsDidChange` để reclamp cả launcher lẫn `activePanel` khi xoay màn hình. Kích thước panel tự co `MIN(352.0, MAX(220.0, H - 24.0))` để không tràn dọc ở màn hình ngang (landscape).
  - **Animation:** Spring/ease-out `0.18s` khi mở (`scale 0.92 -> 1.0`, `alpha 0 -> 1`) và `0.14s` khi đóng.
- **Điểm cần kiểm thử thực tế trên máy:** Độ mượt thực tế trên iPhone có notch/Dynamic Island và trường hợp màn hình landscape rất thấp (< 350pt).
