# HIDDEN ROLES DEVICE TEST REPORT
**Project:** `TEST` (`AdsControl.dylib` — Làng Sói 5.40.1196)  
**Overall Device Status:** `BLOCKED`

---

## 1. Build & Environment Status

- **Local Host (Windows):** `Build/verify_env.ps1` xác nhận thiếu toàn bộ toolchain Apple/Theos trên Windows (`MISSING clang`, `clang++`, `ld64`, `xcodebuild`, `codesign`, `ldid`, `zsign`, `dpkg-deb`), chỉ có `git` và `python`.
- **GitHub Actions CI (`ubuntu-22.04` Theos):**
  - Run `48105083626` (commit `391f38e`): `status=completed`, `conclusion=success`.
  - Artifact: `AdsControl-iOS-ARM64-Theos` (`226,175` bytes, `expired=false`).
- **Physical iOS Device Validation (Phase 7):** Chưa thể thực hiện trên iPhone thật (chưa tải artifact `AdsControl-iOS-ARM64-Theos` để ký lại IPA/cài máy thật và chưa có nguồn dữ liệu test được Wolvesville cấp phép).

---

## 2. Next Actions Required to Unblock Device Validation

1. Tải artifact `AdsControl-iOS-ARM64-Theos` từ GitHub Actions run `48105083626` (`https://github.com/CODEMMO-VN/Wolvesville/actions/runs/48105083626`), giải nén `AdsControl.dylib` / `AdsControl.deb`.
2. Nhận thông số `WolvesvilleAuthorizedTestFeedURL` + xác thực phiên test từ Wolvesville.
3. Ký lại IPA với `AdsControl.dylib` mới, cài lên iPhone thật, mở tab `TEST` trong phiên test được cấp phép, và ghi lại ảnh chụp màn hình + log đối chiếu từng người chơi.
