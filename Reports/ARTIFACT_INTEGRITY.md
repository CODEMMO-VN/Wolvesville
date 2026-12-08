# ARTIFACT INTEGRITY REPORT
**CI Run:** `48119869189` | **Commit:** `5c0a772` | **Artifact:** `AdsControl-iOS-ARM64-Theos`

- **API Verification (`api.github.com`):** `status=completed`, `conclusion=success`, `size_in_bytes=259000`, `expired=false`.
- **Packaged Files (`.github/workflows/build-ios-adscontrol.yml`):** `AdsControl.dylib`, `AdsControl.deb`, `Reports/SHA256SUMS_CI.txt`, `Logs/`.
- **Build Configuration (`Makefile` & `Build/control`):** `TARGET := iphone:clang:latest:14.0`, `ARCHS := arm64`, `Package: com.heallios.adscontrol`, `Architecture: iphoneos-arm64`, 19 `.m/.mm` sources, 5 Apple system frameworks (`UIKit`, `Foundation`, `QuartzCore`, `CoreGraphics`, `Network`).
- **Windows Host Limitation:** Unauthenticated `archive_download_url` returns HTTP 401/403 from GitHub; download the `.zip` via signed-in browser on `https://github.com/CODEMMO-VN/Wolvesville/actions/runs/48119869189` to inspect `Reports/SHA256SUMS_CI.txt` and `AdsControl.dylib` directly.
