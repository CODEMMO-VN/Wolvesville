# DEPENDENCY REPORT — `AdsControl`

## 1. Target Application (`com.Heallios.WerewolvesVoiceOnline` v5.40.1196)
- **Main Executable:** `Payload/LngSi.app/LngSi` (Mach-O ARM64, `7,676,144` bytes)
- **Engine Framework:** `Payload/LngSi.app/Frameworks/UnityFramework.framework/UnityFramework` (Mach-O ARM64, `162,295,888` bytes, IL2CPP v31)
- **Original IPA:** Untouched (`C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa`, `390,642,320` bytes)

## 2. `AdsControl.dylib` System Framework Dependencies
When compiled via `Build/build_adscontrol.sh` on macOS/Theos:
- `UIKit.framework` (`UIWindow`, `UIView`, `UIPanGestureRecognizer`, `UITapGestureRecognizer`, `UIButton`, `UILabel`, `safeAreaInsets`)
- `Foundation.framework` (`NSBundle`, `NSUserDefaults`, `NSNotificationCenter`, `NSDateFormatter`)
- `QuartzCore.framework` (`CALayer`, `CAShapeLayer`)
- `CoreGraphics.framework` (`CGRect`, `CGPoint`, `CGSize`)
- `Network.framework` (`nw_path_monitor_t` — iOS 12+ network reachability check)
- **Zero third-party/jailbreak dependencies:** Does **not** link `CydiaSubstrate`, `libsubstrate`, or `ElleKit` (uses pure `__attribute__((constructor))` + `NSNotificationCenter`), making it compatible with jailed ESign `.dylib` injection once compiled and signed!

## 3. Install Name & Architecture
- **Required Architecture:** `arm64` (`iphoneos-arm64`)
- **Required Install Name for ESign:** `@executable_path/Frameworks/AdsControl.dylib`
