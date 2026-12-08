# PHASE E — BUILD VALIDATION (`BUILD_VALIDATION.md`)
- **Trạng thái:** `BLOCKED`
- **Build Attempts:** `1` (preflight check trên Windows: `Logs/windows_preflight.log`)
- **Successful Builds:** `0`
- **Chi tiết giới hạn xác minh trực tiếp:**
  - Máy hiện tại chạy `Microsoft Windows NT 10.0.26100.0`.
  - Thiếu `clang`, `clang++`, `ld64`, `lld-link`, `xcodebuild`, `codesign`, `ldid`, `zsign`, `dpkg-deb`, `Theos`, `iPhoneOS.sdk`.
  - Không thể biên dịch `AdsControl.dylib` ARM64 Mach-O, kiểm tra `lipo -info` / `otool -L`, hoặc tạo `AdsControl.deb` trên Windows.
  - **Không tạo binary giả.** Script chuẩn bị sẵn cho macOS Xcode: `Build/build_adscontrol.sh`.
