# HIDDEN ROLES DEVICE TEST REPORT
**Project:** `TEST` (`AdsControl.dylib` — Làng Sói 5.40.1196)  
**Overall Device Status:** `BLOCKED`

---

## 1. Build & Environment Status

- **Local Host (Windows):** `Build/verify_env.ps1` xác nhận thiếu toàn bộ toolchain Apple/Theos trên Windows (`MISSING clang`, `clang++`, `ld64`, `xcodebuild`, `codesign`, `ldid`, `zsign`, `dpkg-deb`), chỉ có `git` và `python`.
- **GitHub Actions CI (`ubuntu-22.04` Theos):**
  - Run `48101999521` (commit `18de686`): `status=completed`, `conclusion=failure` tại Step 4 (`Build AdsControl.dylib and AdsControl.deb via Theos`).
  - Truy xuất log chi tiết Step 4 trên trình duyệt bị chặn bởi màn hình đăng nhập GitHub (`BLOCKED / AUTH_REQUIRED`).
- **Physical iOS Device Validation (Phase 7):** Chưa thể thực hiện (chưa có `AdsControl.dylib` build mới đạt `success`, chưa cài lên iPhone thật, và chưa có nguồn dữ liệu test được Wolvesville cấp phép).

---

## 2. Next Actions Required to Unblock Device Validation

1. Đăng nhập GitHub trong cửa sổ trình duyệt để đọc chính xác lỗi compiler/linker tại Step 4 của workflow `Build AdsControl iOS (ARM64)` và sửa cho tới khi CI ra artifact `AdsControl-iOS-ARM64-Theos` (`conclusion=success`).
2. Nhận thông số `WolvesvilleAuthorizedTestFeedURL` + xác thực phiên test từ Wolvesville.
3. Ký lại IPA với `AdsControl.dylib` mới, cài lên iPhone thật, mở tab `TEST` trong phiên test được cấp phép, và ghi lại ảnh chụp màn hình + log đối chiếu từng người chơi.
