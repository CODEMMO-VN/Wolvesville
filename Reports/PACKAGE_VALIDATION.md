# PHASE F — PACKAGE VALIDATION (`PACKAGE_VALIDATION.md`)
- **Trạng thái:** `BLOCKED`
- **Lý do:** Chưa có `AdsControl.dylib` hoặc `AdsControl.deb` được biên dịch từ PHASE E (`BUILD_VALIDATION.md`) do thiếu toolchain iOS trên Windows.
- **Các bước kiểm tra đang chờ thực hiện trên macOS:** `lipo -info AdsControl.dylib`, `otool -L AdsControl.dylib`, `dpkg-deb -I AdsControl.deb`, `dpkg-deb -c AdsControl.deb`, `shasum -a 256`.
