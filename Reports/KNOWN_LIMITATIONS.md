# KNOWN LIMITATIONS (`KNOWN_LIMITATIONS.md`)

1. **Windows Host Toolchain:** Cannot compile Mach-O ARM64 `AdsControl.dylib` or sign `.ipa` locally on Windows (`clang`, `ld64`, `iPhoneOS.sdk`, `xcodebuild`, `codesign` missing). Resolved via `Build/ios_build.sh` on macOS or `.github/workflows/build-ios-adscontrol.yml`.
2. **Standalone Dylib Entitlement Scope:** Without hooking IL2CPP `DataAdmin::IsAllowShowInterstitialAds` or PlayFab private APIs, `AdsEntitlementService` reports network reachability and directs users to the official in-game `Home -> Remove Ads` flow (`Unavailable` instead of spoofing `Active`).
3. **Simulator / Device Runtime:** UI animation smoothness, Touch pass-through inside Unity Metal/OpenGL views, and ESign loading on physical iPhone remain `NOT RUN` until `AdsControl.dylib` is compiled on macOS.
