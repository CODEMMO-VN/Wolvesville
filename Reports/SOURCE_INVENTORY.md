# SOURCE INVENTORY (`SOURCE_INVENTORY.md`)

| File | Language | Purpose | Dependencies | Status |
|---|---|---|---|---|
| `Source/AdsControlEntry.mm` | Objective-C++ | `__attribute__((constructor))` entry point | `AdsControlLifecycle.h` | `PASS` (Static) |
| `Source/AdsControlLifecycle.h/.m` | Objective-C | Target bundle guard, singleton window overlay, rotation & refresh coordinator | `UIKit`, `AdsFloating*`, `AdsControlPanel`, `AdsEntitlementService`, `AdsStatusPresenter` | `PASS` (Static) |
| `Source/AdsOverlayTheme.h/.m` | Objective-C | Dark Glass `#0D1119`, Cyan `#00E5FF`, Gold `#F5C451` palette | `UIKit` | `PASS` (Static) |
| `Source/AdsFloatingLauncher.h/.m` | Objective-C | `48pt` floating button, cyan border, vector `UIBezierPath` icon | `UIKit`, `QuartzCore`, `AdsOverlayTheme.h` | `PASS` (Static) |
| `Source/AdsFloatingDragHandler.h/.m` | Objective-C | `UIPanGestureRecognizer` + `UITapGestureRecognizer`, `safeAreaInsets` clamp | `UIKit`, `AdsFloatingPositionStore.h` | `PASS` (Static) |
| `Source/AdsFloatingPositionStore.h/.m` | Objective-C | `NSUserDefaults` normalized `[0..1]` coordinates & visibility | `UIKit` | `PASS` (Static) |
| `Source/AdsEntitlementService.h/.m` | Objective-C | `NWPathMonitor` reachability, `5.0s` timeout, `isChecking` lock | `Foundation`, `Network` | `PASS` (Static) |
| `Source/AdsStatusPresenter.h/.m` | Objective-C | Ad status model & cached `NSDateFormatter` | `Foundation`, `AdsEntitlementService.h` | `PASS` (Static) |
| `Source/AdsControlPanel.h/.m` | Objective-C | Dark Glass `ADS CONTROL PANEL`, `UIScrollView` body, header drag | `UIKit`, `AdsOverlayTheme.h`, `AdsStatusPresenter.h` | `PASS` (Static) |
