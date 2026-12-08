# IOS LOADING DIAGNOSTICS
**Target:** `com.Heallios.WerewolvesVoiceOnline` (`5.40.1196`)  
**Dylib:** `AdsControl.dylib` (`@executable_path/Frameworks/AdsControl.dylib`, `ARCHS := arm64`, `TARGET := iphone:clang:latest:14.0`)

---

## 1. Loading Chain Verification (Static & Build Level)
1. **IPA → Executable:** `Payload/LngSi.app/LngSi` (uses `LC_RPATH: @executable_path/Frameworks`).
2. **Dylib Frameworks:** `UIKit`, `Foundation`, `QuartzCore`, `CoreGraphics`, `Network` (zero `CydiaSubstrate` dependency — compatible with jailed ESign injection).
3. **Constructor Entry (`Source/AdsControlEntry.mm`):** `__attribute__((constructor)) AdsControlDylibInit` calls `[[AdsControlLifecycle sharedInstance] startIfTargetApplication]`.
4. **Bundle ID & Extension Guard (`Source/AdsControlLifecycle.m:61-66`):** Skips `.appex` extensions, does NOT hard-block modified ESign `CFBundleIdentifier` values.
5. **Unity Window Timing (`Source/AdsControlLifecycle.m:70-89`):** Observes `UIApplicationDidBecomeActiveNotification`, `UIWindowDidBecomeKeyNotification`, `UIDeviceOrientationDidChangeNotification`, plus delayed `0.5s`, `1.5s`, `3.0s` main-queue `ensureOverlayAttached` retries.
6. **Window Re-attach (`Source/AdsControlLifecycle.m:169-174`):** Checks `self.overlayRoot.superview != keyWindow` and re-attaches single `overlayRoot` + `AdsFloatingLauncher`.

## 2. Physical Device Status
- **Device Verification:** `NOT TESTED` (`DEVICE TEST NOT PERFORMED` on physical iPhone).
