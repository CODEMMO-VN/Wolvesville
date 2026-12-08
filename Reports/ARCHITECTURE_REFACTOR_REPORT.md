# ARCHITECTURE REFACTOR REPORT — SEPARATING MISC & HIDDEN ROLES FROM ADSCONTROL
**Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST`  
**Refactor Commit:** `4fcd09a` (`origin/main`)  
**Verified ARM64 CI Build:** GitHub Actions Run `48116132567` (`status=completed`, `conclusion=success`, artifact `AdsControl-iOS-ARM64-Theos`, `255,174` bytes)

---

## 1. Cấu trúc trước refactor (`e46021d`)

- `AdsControlPanel.m` (~818 dòng) chứa trực tiếp toàn bộ UI, `UITableViewDataSource`/`Delegate`, `UITextFieldDelegate`, và các handler của Hidden Roles (`showRolesSwitch`, `testSearchField`, `testPlayerTable`, `testDetailTextView`) lẫn toàn bộ 4 control của MISC (`miscVoiceDeadSwitch`, `miscVoiceMutedSwitch`, `miscIdxToSlider`, `miscSpamThrowSwitch`).
- `AdsControlLifecycle.m` chứa toàn bộ callback `onTest*` và `onMisc*`, đồng thời trực tiếp đọc/ghi `settings.misc*` vào `MiscTestController`.
- `AdsFloatingPositionStore.m` trộn cài đặt `miscVoiceWhenDead`, `miscVoiceWhenMuted`, `miscIdxTo`, `miscSpamThrow` vào `AdsControlSettings`.
- `MiscTestController.m` gộp cả 4 chức năng MISC vào 1 class duy nhất.

---

## 2. Cấu trúc sau refactor (`4fcd09a`)

```
AdsControl Core (UI Shell & Shared Infrastructure)
  ├── AdsControlEntry.mm
  ├── AdsControlLifecycle.h/.m       (chỉ khởi tạo modules & gắn launcher/panel)
  ├── AdsControlPanel.h/.m           (chỉ dựng khung 5 tab & gắn SectionViews)
  ├── AdsOverlayTheme.h/.m           (Dark/Light Black-White theme)
  ├── AdsFloatingLauncher.h/.m       (nút nổi đơn)
  ├── AdsFloatingDragHandler.h/.m    (kéo thả & Safe Area)
  ├── AdsFloatingPositionStore.h/.m  (chỉ giữ settings của AdsControl Core)
  └── AdsDiagnosticLogger.h/.m       (shared diagnostic ring buffer)

Ads Module
  ├── AdsEntitlementService.h/.m
  └── AdsStatusPresenter.h/.m

HiddenRoles Module (Độc lập, không phụ thuộc Ads/Misc)
  ├── HiddenRolesModels.h/.m
  ├── HiddenRolesLogger.h/.m
  ├── RoleDataValidator.h/.m
  ├── PlayerRoleRepository.h/.m
  ├── MatchStateTracker.h/.m
  ├── TestDataProvider.h/.m
  ├── HiddenRolesPresenter.h/.m
  ├── HiddenRolesManager.h/.m
  └── HiddenRolesSectionView.h/.m    (UI + UITableView + Search + handlers tự quản)

Misc Module (Độc lập, không phụ thuộc Ads/HiddenRoles)
  ├── MiscModels.h/.m                (MiscFeatureStatus enum & labels)
  ├── MiscSettings.h/.m              (NSUserDefaults riêng cho 4 cài đặt MISC)
  ├── MiscVoiceWhenDeadController.h/.m
  ├── MiscVoiceWhenMutedController.h/.m
  ├── MiscIdxToController.h/.m
  ├── MiscThrowItemController.h/.m
  ├── MiscManager.h/.m               (điều phối 4 controller + MiscSettings)
  └── MiscSectionView.h/.m           (UI card MISC + theme + handlers tự quản)
```

---

## 3. Dependency Graph (Không có Circular Dependency)

- `AdsControlLifecycle` → `AdsControlPanel`, `AdsEntitlementService`, `AdsStatusPresenter`, `AdsControlSettings`, `HiddenRolesManager`, `MiscManager`
- `AdsControlPanel` → `HiddenRolesSectionView`, `MiscSectionView`, `AdsOverlayTheme`, `AdsEntitlementService`, `AdsStatusPresenter`, `AdsControlSettings`, `AdsDiagnosticLogger`
- `HiddenRolesSectionView` → `HiddenRolesManager`, `AdsOverlayTheme`
- `MiscSectionView` → `MiscManager`, `AdsOverlayTheme`
- `MiscManager` → `MiscSettings`, `MiscVoiceWhenDeadController`, `MiscVoiceWhenMutedController`, `MiscIdxToController`, `MiscThrowItemController`
- **Không có cạnh phụ thuộc nào giữa `Ads`, `HiddenRoles` và `Misc`.** (Khi `HiddenRolesSectionView` xóa phiên qua `onSessionCleared`, `AdsControlPanel` chuyển tiếp tín hiệu sang `MiscManager.stopActiveTestsForReason:` mà không làm `HiddenRoles` biết tới `Misc`).

---

## 4. Logic đã tách khỏi `AdsControlPanel.m` & `AdsControlLifecycle.m`

- **Đã tách khỏi `AdsControlPanel.m`:** Toàn bộ `UITableViewDataSource`, `UITableViewDelegate`, `UITextFieldDelegate`, 12+ UI properties của Hidden Roles & MISC, 10+ action handlers (`handleShowRolesSwitchChanged:`, `handleTestRefresh`, `handleTestClear`, `handleTestExport`, `handleTestSearchEdited:`, `handleMiscVoiceDeadChanged:`, `handleMiscVoiceMutedChanged:`, `handleMiscIdxToChanged:`, `handleMiscSpamThrowChanged:`).
- **Đã tách khỏi `AdsControlLifecycle.m`:** Toàn bộ `onTestRefreshTapped`, `onTestClearTapped`, `onTestExportTapped`, `onTestSearchChanged`, `onTestPlayerSelected`, `onMiscVoiceDeadChanged`, `onMiscVoiceMutedChanged`, `onMiscIdxToChanged`, `onMiscSpamThrowChanged`, và đoạn khôi phục `settings.misc*`.
- **Đã tách khỏi `AdsFloatingPositionStore.m`:** 4 properties & 4 `NSUserDefaults` keys của MISC chuyển sang `MiscSettings.m`.
- **Đã xóa file trùng lặp:** `Source/MiscTestController.h/.m` (thay bằng `MiscModels`, `MiscSettings`, 4 feature controllers và `MiscManager`).

---

## 5. Kết quả Kiểm thử & Build

- **Static Audit:** `python Tests/static_audit.py` → `STATIC_AUDIT files=56 checks=241 errors=0` (**PASS**).
- **Unit & Regression Tests:** `python Tests/test_adscontrol_logic.py` → `Ran 25 tests in 0.001s OK` (**PASS** — bao gồm toàn bộ regression tests của Ads, Theme, Settings, Hidden Roles và MISC).
- **ARM64 Build (Theos):** GitHub Actions Run `48116132567` (commit `4fcd09a`) → `status=completed`, `conclusion=success`, artifact `AdsControl-iOS-ARM64-Theos` (`255,174` bytes) (**PASS**).
- **Những vấn đề còn tồn tại:** Chưa có staging/test endpoints từ Wolvesville cho Ads/HiddenRoles/Misc và chưa kiểm thử runtime trực tiếp trên iPhone vật lý (`DEVICE TEST NOT PERFORMED`).
