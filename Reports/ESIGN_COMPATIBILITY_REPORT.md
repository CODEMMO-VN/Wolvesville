# PHASE G — ESIGN COMPATIBILITY REPORT (`ESIGN_COMPATIBILITY_REPORT.md`)
- **Trạng thái:** `Static Reviewed` (Hướng dẫn sẵn sàng; kiểm chứng nạp thực tế trên iPhone đang `BLOCKED` do chưa có `AdsControl.dylib`)
- **Phân tích tương thích ESign:**
  - **Import được:** ESign hỗ trợ thêm trực tiếp `.dylib` (`@executable_path/Frameworks/AdsControl.dylib`) vào `Làng Sói-5.40.1196.ipa` trước khi ký bằng certificate cá nhân.
  - **Phân biệt giữa Import vs Nạp thực tế:** Chỉ tạo `AdsControl.dylib` đúng chuẩn Mach-O `arm64`, không phụ thuộc `CydiaSubstrate`, có `__attribute__((constructor))` mới giúp ESign chèn `LC_LOAD_DYLIB` và chạy được trên máy chưa jailbreak. Hiện tại chưa thể kiểm chứng nạp thực tế vì chưa biên dịch `AdsControl.dylib`.
- **Chi tiết thao tác ESign:** Xem `Reports/ESIGN_INTEGRATION.md`.
