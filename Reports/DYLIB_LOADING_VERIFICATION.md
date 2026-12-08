# DYLIB LOADING VERIFICATION (STATIC PRE-INSTALL)
**Target Executable:** `Payload/LngSi.app/LngSi` (`LC_RPATH: @executable_path/Frameworks`)

1. **Dylib Injection & Install Name:** `Makefile` builds `AdsControl.dylib` (ARM64, `-fobjc-arc -fvisibility=hidden`), matching `LngSi` `@executable_path/Frameworks`.
2. **Constructor (`Source/AdsControlEntry.mm`):** `AdsControlDylibInit` invokes `[[AdsControlLifecycle sharedInstance] startIfTargetApplication]` inside `@autoreleasepool`.
3. **Extension & Bundle ID Safety (`Source/AdsControlLifecycle.m:61-66`):** Ignores `.appex`; does not hard-reject ESign-modified `CFBundleIdentifier`.
4. **Unity Window Timing (`Source/AdsControlLifecycle.m:70-89`):** Listens to `UIApplicationDidBecomeActiveNotification`, `UIWindowDidBecomeKeyNotification`, `UIDeviceOrientationDidChangeNotification`, plus `0.5s`/`1.5s`/`3.0s` main-queue `ensureOverlayAttached` retries.
5. **Single Overlay & Re-attach (`Source/AdsControlLifecycle.m:169-174`):** Attaches one `overlayRoot` + one `AdsFloatingLauncher`; re-attaches if `keyWindow` changes.
6. **Runtime Execution Status:** **NOT TESTED** on physical iPhone (`DEVICE TEST NOT PERFORMED`).
