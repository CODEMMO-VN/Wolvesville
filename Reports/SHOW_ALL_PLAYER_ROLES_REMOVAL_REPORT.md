# SHOW ALL PLAYER ROLES REMOVAL REPORT

- **Removal Commit:** `acb93cbc1cdc8d70da35f239534cbf5f59c8c987`
- **CI ARM64 Build:** GitHub Actions Run `48278016525` (`completed` / `success`, `2026-12-09T10:08:24Z` -> `2026-12-09T10:09:14Z`)
- **CI Artifact:** `AdsControl-iOS-ARM64-Theos` (Artifact ID `16268559530`, `305428` bytes, `Expired=False`)
- **Static Audit:** `python Tests/static_audit.py` -> `STATIC_AUDIT files=50 checks=223 errors=0`
- **Unit & Integration Tests:** `python Tests/test_adscontrol_logic.py` -> `Ran 56 tests in 0.023s — OK`

---

## 1. Danh sách 24 File Đã Xóa

- `Source/HiddenRolesModels.h`, `Source/HiddenRolesModels.m`
- `Source/HiddenRolesLogger.h`, `Source/HiddenRolesLogger.m`
- `Source/HiddenRolesManager.h`, `Source/HiddenRolesManager.m`
- `Source/HiddenRolesPresenter.h`, `Source/HiddenRolesPresenter.m`
- `Source/HiddenRolesSectionView.h`, `Source/HiddenRolesSectionView.m`
- `Source/HiddenRolesTestService.h`, `Source/HiddenRolesTestService.m`
- `Source/MatchStateTracker.h`, `Source/MatchStateTracker.m`
- `Source/PlayerCardRoleRenderer.h`, `Source/PlayerCardRoleRenderer.m`
- `Source/PlayerRoleRepository.h`, `Source/PlayerRoleRepository.m`
- `Source/RoleDataValidator.h`, `Source/RoleDataValidator.m`
- `Source/ShowAllPlayerRolesController.h`, `Source/ShowAllPlayerRolesController.m`
- `Source/TestDataProvider.h`, `Source/TestDataProvider.m`

---

## 2. Danh sách File Đã Chỉnh sửa

| File | Thay đổi đã thực hiện |
|---|---|
| `Makefile` | Gỡ 12 file `.m` của Show All Player Roles khỏi `AdsControl_FILES` |
| `Source/AdsFloatingPositionStore.h/.m` | Gỡ `showAllPlayerRoles` property và `kAdsShowAllRolesKey` |
| `Source/AdsControlPanel.h/.m` | Gỡ `HiddenRolesManager`, `HiddenRolesSectionView`, `onShowAllRolesChanged`, check `containsTableView:` trong `shouldReceiveTouch:`; đẩy `_miscView` (`y=4`), `_multiChannelChatView` (`y=180`), `_debugView` (`y=404`) lên gọn gàng (`_testPage` height `664.0`), không để khoảng trống |
| `Source/AdsControlLifecycle.m` | Gỡ `hiddenRolesManager`, `ShowAllPlayerRolesController`, và lời gọi `startLiveSync` / `stopLiveSync` / `clearAllCardIndicators` |
| `Source/ToolkitDebugManager.m` | Gỡ `@"Show All Player Roles"` khỏi `trackedModuleOrder` |
| `Source/Il2CppRuntimeBridge.h/.m` | Gỡ `Il2CppLiveMatchSnapshot`, `captureLiveMatchSnapshot`, `mapGameStage:`, `restoreTrackedCardEntry:`, `applyPlayerCardRoleIndicatorsWithAuthorizedRoles:`, và `clearTrackedPlayerCardRoleIndicators:` |
| `Tests/test_adscontrol_logic.py` | Gỡ các test riêng của Show All Player Roles; giữ lại toàn bộ test của `Ads Control`, `Multi-Channel Chat`, `Spam Throw Item`, `Il2CppRuntimeBridge`, `Shared UI`, và `ToolkitDebugSystem` |

---

## 3. Hook, Callback & Timer Đã Gỡ

- `ShowAllPlayerRolesController` (`2.0s` `NSTimer` live sync)
- `HiddenRolesManager.onMatchEnded` và `HiddenRolesSectionView.onSessionCleared`
- `AdsControlPanel` `onShowAllRolesChanged` callback
- `Il2CppRuntimeBridge` card badge mutation (`ShowRevealRoleUI`, `_goMaskRoleRevealed`, `_imgRoleRevealed`)

---

## 4. Thành phần Dùng chung Được Giữ lại & Lý do

- `Il2CppRuntimeBridge`: Giữ nguyên `ensureResolved`, `runOnMainThreadSync:`, `isUnityObjectAlive:`, `findClassNamespace:name:`, `findActiveUnityObjectOfClass:`, `read*Field:`, `invoke*Method:`, `captureLiveAdsDiagnostics`, `inspectOrExecuteThrowItemWithEnabled:`, và `captureLiveChatSnapshotWithAllowedChannelMask:` vì đang phục vụ trực tiếp cho `Ads Control`, `Spam Throw Item`, và `Multi-Channel Chat`.
- `Multi-Channel Chat`, `Spam Throw Item`, `Ads Control`, `ToolkitDebugManager` & Shared UI/Theme: Bảo toàn nguyên vẹn 100%.

---

## 5. Kiểm tra Reference Còn sót & Kết quả Build/Test

- **Dangling Reference Check (`Makefile`, `Source/*.h`, `Source/*.m`, `Source/*.mm`):** `ZERO REMAINING REFERENCES IN SOURCE/MAKEFILE`.
- **Static Audit:** `STATIC_AUDIT files=50 checks=223 errors=0`.
- **Test Suite:** `Ran 56 tests in 0.023s — OK`.
- **ARM64 Build:** Run `48278016525` (`completed` / `success`), Artifact `AdsControl-iOS-ARM64-Theos` (`16268559530`, `305428` bytes).
- **Rủi ro / Trạng thái còn tồn tại:** Chưa chạy cài đặt & kiểm chứng runtime trực tiếp trên iPhone vật lý (`DEVICE_RUNTIME_PASS = UNVERIFIED`).
