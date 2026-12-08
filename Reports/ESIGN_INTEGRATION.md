# ESIGN INTEGRATION GUIDE — `Làng Sói v5.40.1196`

## 1. Format Compatibility (`.dylib` vs `.deb` vs `.framework`)
- **`.dylib` (`AdsControl.dylib`):** **Directly supported by ESign** on non-jailbroken (jailed) iOS devices. ESign copies the `.dylib` into `Payload/LngSi.app/Frameworks/`, adds an `LC_LOAD_DYLIB` (`@executable_path/Frameworks/AdsControl.dylib`) load command into `LngSi`, and signs both the `.dylib` and the app with your Apple Certificate + Provisioning Profile.
- **`.deb` (`AdsControl.deb`):** Primarily for **jailbroken** package managers (Sileo/Zebra). Some versions of ESign can extract a `.dylib` from a `.deb` when Substrate is absent, but because `AdsControl` uses zero Substrate hooks (`__attribute__((constructor))` only), **injecting `AdsControl.dylib` directly** is cleaner and avoids Substrate dependency failures on jailed iPhones.
- **`.framework`:** Supported by ESign, unnecessary here because `AdsControl` has no external bundle resources (all icons are drawn with CoreGraphics `UIBezierPath`).

## 2. Prerequisites Before ESign Injection
1. Compile `AdsControl.dylib` on macOS (or GitHub Actions macOS runner) using `Build/build_adscontrol.sh`.
2. Verify `lipo -info AdsControl.dylib` reports `arm64` and `otool -L` shows `@executable_path/Frameworks/AdsControl.dylib` + Apple system frameworks only.

## 3. ESign Workflow (Once `AdsControl.dylib` Is Built)
1. Import `Làng Sói-5.40.1196.ipa` and `AdsControl.dylib` into ESign.
2. Select `Làng Sói` -> **Signature**.
3. Open **More Settings** -> **Add Library** -> choose `AdsControl.dylib`.
4. Ensure your valid Apple Certificate & `.mobileprovision` are selected (keep or match `Bundle ID` per your certificate).
5. Tap **Signature** -> **Install** on iPhone.
6. Launch the game; the 48pt cyan-bordered floating launcher appears after `UIApplicationDidBecomeActiveNotification`.
