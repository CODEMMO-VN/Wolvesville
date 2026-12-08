# AdsControl Floating Mod Menu — `Làng Sói v5.40.1196`

## Trạng thái hiện tại: `BLOCKED` (Thiếu toolchain biên dịch iOS ARM64 trên Windows)

- **Đã hoàn thành:** Toàn bộ mã nguồn Objective-C/Objective-C++ (`Source/`), script build macOS/Theos (`Build/build_adscontrol.sh`), cấu hình `.deb` (`Build/control`), kiểm tra môi trường (`Logs/windows_preflight.log`), báo cáo kỹ thuật & hướng dẫn ESign (`Reports/`).
- **Chưa thể tạo trên máy Windows hiện tại:** `AdsControl.dylib`, `AdsControl.deb`, `LàngSói_AdsControl_v1.0.ipa` (do thiếu `clang`/`ld64`/`iPhoneOS.sdk`/macOS Xcode/`dpkg-deb`).
- **Bước tiếp theo để hoàn tất:** Chạy `bash Build/build_adscontrol.sh` trên máy macOS có Xcode (hoặc GitHub Actions `macos-latest`), sau đó dùng `AdsControl.dylib` theo hướng dẫn trong `Reports/ESIGN_INTEGRATION.md`.
