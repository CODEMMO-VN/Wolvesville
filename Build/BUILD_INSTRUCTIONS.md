# iOS Build Instructions (`AdsControl.dylib` & `AdsControl.deb`)

1. Copy `ADS_CONTROL_OUTPUT/` to a macOS host with Xcode installed (or a `macos-latest` GitHub Actions runner).
2. Run:
   ```bash
   bash Build/ios_build.sh
   ```
3. The script sequentially runs:
   - `Build/verify_ios_environment.sh` (verifies `xcrun`, `iPhoneOS.sdk`, `clang++`)
   - `Build/build_adscontrol.sh` (compiles `arm64` `AdsControl.dylib` with `-fobjc-arc`, `@executable_path/Frameworks/AdsControl.dylib`, links `UIKit`, `Foundation`, `QuartzCore`, `CoreGraphics`, `Network`, and packages `AdsControl.deb` if `dpkg-deb` is installed)
   - `Build/verify_binary.sh` (`lipo -info` + `otool -L`)
   - `Build/verify_package.sh` (`dpkg-deb -I` / `-c`)
4. Inject `AdsControl.dylib` into `Làng Sói-5.40.1196.ipa` using ESign (`Reports/ESIGN_INTEGRATION.md`).
