# INDEPENDENT FUNCTIONAL AUDIT — ADS CONTROL & SHOW ALL HIDDEN ROLES
**Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST`  
**Git Branch / Head:** `main` @ `1062e17`  
**Latest Verified ARM64 CI Build:** GitHub Actions Run `48111415458` (`status=completed`, `conclusion=success`, artifact `AdsControl-iOS-ARM64-Theos`, `236,235` bytes)

---

## 1. Tóm tắt tình trạng thực tế

Dự án **AdsControl** đã hoàn thiện phần khung giao diện UIKit 5 tab (`Dash`, `Set`, `Ads`, `Logs`, `TEST`), theme Đen/Trắng (Matrix Hub), lưu trữ cài đặt qua `NSUserDefaults`, kiến trúc 7 module cho Hidden Roles và build thành công file `AdsControl.dylib` / `AdsControl.deb` ARM64 trên GitHub Actions.

**Tuy nhiên, về mặt chức năng cốt lõi trên game thực tế:**
- **Ads Control** và **SHOW ALL HIDDEN ROLES** hiện mới hoàn chỉnh ở tầng **UI + Logic nội bộ + Lưu trạng thái + Parser/Validator**, còn **mắt xích kết nối vào hệ thống game/server kiểm thử của Wolvesville đang bị ĐỨT (`BLOCKED`)** do chưa có API/entitlement bridge và chưa có nguồn dữ liệu kiểm thử được cấp phép (`WolvesvilleAuthorizedTestFeedURL`).
- **Kiểm thử trên iPhone thật (`iPhone Runtime Verification`):** **CHƯA THỰC HIỆN (`NOT TESTED`)** trong môi trường Windows hiện tại.

---

## 2. Những yêu cầu đã bị hiểu sai hoặc triển khai chưa tới ở các lần trước

1. **Hiểu sai ở các bản đầu tiên (`AdsControl` & `HiddenRolesTestService`):** Ban đầu `HiddenRolesTestService` chỉ là 1 service tóm tắt 4 dòng text tĩnh (`Session`, `Data Source`, `Players`, `Roles`) không có danh sách người chơi, không có `Role Ability`, `Role Status`, không phân biệt tài khoản hiện tại với người chơi khác. (Đã được thay thế ở các commit `18de686` → `1062e17`, nhưng file cũ `Source/HiddenRolesTestService.h/.m` vẫn còn tồn tại trên đĩa dù không link trong `Makefile`).
2. **Thiếu đồng bộ tự động theo trận đấu (`Match-State Auto-Refresh`):** Trong `HiddenRolesManager.m`, hàm `refreshTestDataWithCompletion:` **chỉ chạy khi người dùng bấm nút `Refresh`** (`panel.onTestRefreshTapped` trong `AdsControlLifecycle.m`). Chưa có timer/polling hoặc listener tự động cập nhật khi trạng thái trận thay đổi lúc `SHOW ALL HIDDEN ROLES` đang `ON`.
3. **Nút `Ads Control ON/OFF` chưa điều khiển quảng cáo thực tế:** Trong `AdsEntitlementService.m`, bật `Ads Control = ON` chỉ chạy `NWPathMonitor` kiểm tra mạng rồi trả về `AdsEntitlementStateUnavailable` (`AdsEntitlementErrorNoServerBridge`). Chưa có kết nối tới `DataAdmin` hoặc test entitlement API của Wolvesville.

---

## 3. Đánh giá từng Module (Bảng kiểm toán Section 3)

| Module | Làm gì thực tế | Trạng thái | Tích hợp Runtime | Đầu vào thật / Đầu ra xác minh | Ghi chú / Vấn đề |
|---|---|---|---|---|---|
| `AdsOverlayTheme` | Cung cấp bảng màu Dark (`#0B0B0C`/`#141416`/`#FFFFFF`) & Light (`#FFFFFF`/`#F2F2F4`/`#111113`), lưu `themeMode` vào `NSUserDefaults`. | Hoàn thành | Có (`AdsControlPanel`, `AdsFloatingLauncher`) | Đầu vào: `NSUserDefaults` / UI. Đầu ra: `UIColor`. | Đúng thiết kế Đen/Trắng, không cyan/gold/emoji. |
| `AdsFloatingPositionStore` & `AdsControlSettings` | Lưu tọa độ chuẩn hóa launcher, `launcherVisible`, `launcherSize`, `menuOpacity`, `isDarkTheme`, `adsControlEnabled`, `showAllPlayerRoles` vào `NSUserDefaults`. | Hoàn thành | Có (`AdsControlLifecycle`, `AdsFloatingDragHandler`) | Đầu vào/ra: `NSUserDefaults` (`synchronize`). | Đã unit-test clamping; chưa test persistence trên iPhone thật. |
| `AdsFloatingLauncher` & `AdsFloatingDragHandler` | Nút nổi logo ninja đơn, kéo thả, clamp theo `safeAreaInsets`, lưu vị trí. | Hoàn thành | Có (`AdsControlLifecycle`) | Chưa có bằng chứng runtime iPhone. | An toàn retain cycle (`__weak` trong block, weak `targetView`/`containerView`). |
| `AdsEntitlementService` | Kiểm tra kết nối mạng qua `NWPathMonitor` khi `adsControlEnabled == YES`; luôn trả `Unavailable` nếu không có server bridge. | Chỉ kiểm tra mạng + state | Có (`AdsControlLifecycle`) | **Không có Ads Test API thật** → luôn trả `Test Mode: Blocked (No Ads Test API)`. | Đứt mắt xích `Service -> Authorized Ads API`. Không giả mạo Remove Ads. |
| `AdsStatusPresenter` | Giữ string trạng thái & `lastUpdatedString` (`HH:mm:ss`). | Hoàn thành | Có (`AdsControlLifecycle`, `AdsControlPanel`) | `currentAdStatus` vẫn mang giá trị khởi tạo `"Idle (No SDK hook attached)"`. | `updateAdStatus:` hiện không còn được gọi sau khi bỏ nút `Official Remove Ads Info`. |
| `AdsDiagnosticLogger` & `HiddenRolesLogger` | Ring buffer tối đa 60 dòng trong serial `dispatch_queue_t`, phân loại `[INIT]`, `[ADS]`, `[SETTINGS]`, `[TEST]`, `[TEST_ERR]`. | Hoàn thành | Có | Ghi log thật các thao tác UI/Refresh/Settings. | Thread-safe (đã fix `currentTimestamp` vào `syncQueue` ở `5d90425`). |
| `HiddenRolesModels` | Định nghĩa `HiddenRolePlayerRecord` (`playerId`, `displayName`, `roleId`, `roleDisplayName`, `faction`, `roleAbility`, `roleStatus`, `isLocalPlayer`, `matchId`, `timestamp`, `verificationStatus`). | Hoàn thành | Có | Cấu trúc dữ liệu thuần. | Phân biệt rõ `isLocalPlayer` và trạng thái `VERIFIED/UNKNOWN/STALE/ERROR`. |
| `TestDataProvider` | Đọc `WolvesvilleAuthorizedTestFeedURL` (`Info.plist`) hoặc `HiddenRolesAuthorizedFeedURL` (`NSUserDefaults`); gọi `NSURLSession` HTTPS + parse JSON. | Hoàn thành tầng HTTP/JSON | Có (`HiddenRolesManager`) | **Chưa có URL thật** → luôn trả `TestDataProviderStatusUnavailable` và `@[]`. | Đứt mắt xích `Authorized Test Data Source -> TestDataProvider`. |
| `RoleDataValidator` | Kiểm tra `playerId`/`matchId` (`Error`), lệch `matchId` hoặc quá `120s` (`Stale`), role rỗng/`Unknown` (`Unknown`). | Hoàn thành | Có (`HiddenRolesManager`) | Đã unit-test đủ trường hợp. | Không tự suy đoán `Unknown` thành `Verified`. |
| `PlayerRoleRepository` | Lưu danh sách theo `playerId` trên serial `dispatch_queue_t`, `beginMatchSession:` xóa trận cũ, `replaceRecords:forMatchId:` xử lý người rời trận, `filteredRecordsWithQuery:`. | Hoàn thành | Có (`HiddenRolesManager`) | Đã unit-test 200 players & session purge. | An toàn đa luồng. |
| `MatchStateTracker` | Theo dõi `currentMatchId`, `currentState` (`Lobby`, `Waiting`, `RolePick`, `Night`, `Day`, `Voting`, `End`), `isSessionActive`. | Hoàn thành | Có (`HiddenRolesManager`) | Chỉ cập nhật khi `refreshTestDataWithCompletion:` trả snapshot. | Chưa có hook/listener tự động theo game. |
| `HiddenRolesPresenter` | Format Dashboard VM, row title (`[YOU]` vs other), row subtitle (Status/Faction/Ability/RoleStatus/ID), detail text, export report. | Hoàn thành | Có (`AdsControlPanel`, `HiddenRolesManager`) | Đã kiểm tra logic formatting. | Hiển thị đủ 7 trường yêu cầu. |
| `HiddenRolesManager` | Điều phối `MatchStateTracker`, `TestDataProvider`, `RoleDataValidator`, `PlayerRoleRepository`, `HiddenRolesPresenter`; quản lý `showAllPlayerRoles` ON/OFF. | Hoàn thành phần thủ công | Có (`AdsControlLifecycle`, `AdsControlPanel`) | Khi `OFF`: trả `@[]` nhưng giữ repo; khi `ON`: phụ thuộc `TestDataProvider`. | **Thiếu cơ chế auto-refresh định kỳ hoặc event-driven trong trận.** |
| `AdsControlPanel` & `AdsControlLifecycle` | Vẽ 5 tab, quản lý 1 `overlayRoot` duy nhất trên `keyWindow`, kết nối callback UI -> Manager/Settings. | Hoàn thành | Có (`AdsControlEntry.mm`) | Chưa test render trên iPhone thật. | Mọi nút & switch đều có callback thật. |
| `HiddenRolesTestService` | Service cũ từ bản trước (`f57c2c9`). | **Dead code trên đĩa** | **Không** (đã gỡ khỏi `Makefile` & `AdsControlLifecycle`) | Không được gọi. | Nên xóa hoặc archive sau khi xác nhận không dùng. |

---

## 4. Kiểm tra luồng hoạt động đầu cuối (End-to-End Flow)

1. **Ads Control Flow:**  
   `UI Switch (Ads Control ON)` → `onAdsControlToggleChanged` → `AdsControlSettings.adsControlEnabled = YES` → `AdsEntitlementService.verifyWithCompletion:` → `NWPathMonitor` → **[ĐỨT TẠI ĐÂY: Không có Authorized Ads Test API / DataAdmin bridge]** → trả `Test Mode: Blocked (No Ads Test API)` → UI cập nhật.
2. **SHOW ALL HIDDEN ROLES Flow:**  
   `UI Switch (SHOW ALL HIDDEN ROLES ON)` → `onShowAllRolesToggleChanged` → `HiddenRolesManager.showAllPlayerRoles = YES` → User bấm `Refresh` → `TestDataProvider.fetchAuthorizedTestSnapshotWithCompletion:` → **[ĐỨT TẠI ĐÂY: Không có `WolvesvilleAuthorizedTestFeedURL` / `HiddenRolesAuthorizedFeedURL`]** → trả `Unavailable` + `@[]` → UI hiển thị `No authorized role data available. Roles remain Unknown.`
3. **Dark / Light Theme Flow:**  
   `UI Segmented (DARK/LIGHT)` → `onThemeChanged` → `AdsOverlayTheme.setCurrentThemeMode:` (`NSUserDefaults`) → `[launcher applyTheme]` + `[activePanel applyTheme]` → `[renderActivePanel]` → Cập nhật tức thời (chưa xác minh thị giác trên iPhone thật).

---

## 5. Đối chiếu yêu cầu ban đầu và kết quả (Bảng Section 7)

| Yêu cầu ban đầu | Code hiện tại | Đã tích hợp | Đã kiểm thử | Kết quả |
|---|---|---|---|---|
| **Ads ON/OFF** | `AdsControlPanel.m`, `AdsControlSettings` | Có | Unit Test (`test_ads_control_toggle_never_spoofs_entitlement`) | **PARTIAL** (UI + state lưu chạy; chưa tác động quảng cáo game) |
| **Ads runtime verification** | `AdsEntitlementService.m` | Có | `NWPathMonitor` code only | **BLOCKED** (Thiếu Ads Test API / entitlement bridge từ Wolvesville) |
| **Show All Hidden Roles** | `HiddenRolesManager`, `AdsControlPanel.m` | Có | Unit Test (22 tests OK) | **BLOCKED** (Thiếu nguồn dữ liệu trận test được cấp quyền) |
| **Toàn bộ người chơi trong trận** | `PlayerRoleRepository`, `TestDataProvider` | Có | Unit Test (200 players) | **BLOCKED** (Chưa có dữ liệu trận thật) |
| **Hidden Role data** | `HiddenRolesModels`, `RoleDataValidator` | Có | Unit Test | **BLOCKED** (Chưa có nguồn dữ liệu trận thật) |
| **Role/Ability status** | `roleAbility`, `roleStatus` trong `HiddenRolesModels.h/.m` | Có | Unit Test (`test_show_all_hidden_roles_and_abilities_fields`) | **BLOCKED** (Chưa có nguồn dữ liệu trận thật) |
| **Cập nhật theo trận** | `MatchStateTracker`, `replaceRecords:forMatchId:` | Chỉ chạy khi bấm `Refresh` | Unit Test | **PARTIAL / BLOCKED** (Thiếu auto-refresh & thiếu nguồn dữ liệu thật) |
| **Show All ON/OFF** | `showRolesSwitch` -> `showAllPlayerRoles` | Có | Unit Test (`test_show_all_player_roles_toggle_hides_ui_preserves_session`) | **PASS (Unit)** / **NOT TESTED (Device)** |
| **Dark Theme** | `AdsOverlayTheme.m` (`#0B0B0C`/`#141416`/`#FFFFFF`) | Có | Unit Test + Build | **PARTIAL** (Chưa test trên iPhone thật) |
| **Light Theme** | `AdsOverlayTheme.m` (`#FFFFFF`/`#F2F2F4`/`#111113`) | Có | Unit Test + Build | **PARTIAL** (Chưa test trên iPhone thật) |
| **Settings persistence** | `AdsControlSettings` (`NSUserDefaults`) | Có | Unit Test | **PARTIAL** (Chưa test restart trên iPhone thật) |
| **Launcher** | `AdsFloatingLauncher`, `AdsFloatingDragHandler` | Có | Unit Test (Safe Area & drag/tap) | **PARTIAL** (Chưa test trên iPhone thật) |

---

## 6. Kết quả kiểm thử theo cấp độ & Bằng chứng

- **Static Audit:** `python Tests/static_audit.py` → `STATIC_AUDIT files=38 checks=165 errors=0` (**PASS**).
- **Unit Tests:** `python Tests/test_adscontrol_logic.py` → `Ran 22 tests in 0.001s OK` (**PASS** — mô phỏng logic bằng Python simulator, không phải Objective-C XCTest trên iOS).
- **Integration Tests:** Chưa chạy integration test trên thiết bị/mạng thật đối với server Wolvesville (**BLOCKED**).
- **ARM64 Build:** GitHub Actions Run `48111415458` (commit `1062e17`) → `status=completed`, `conclusion=success`, artifact `AdsControl-iOS-ARM64-Theos` (`236,235` bytes) (**PASS**).
- **Dylib Load / iPhone Runtime / Authorized Test Session:** **NOT TESTED / DEVICE TEST NOT PERFORMED** (chưa cài lên iPhone vật lý).

---

## 7. Danh sách các lỗi / thiếu sót cần xử lý theo thứ tự ưu tiên

1. **[P0 — BLOCKED External] Thiếu Authorized Role Data Source & Ads Test API từ Wolvesville:** Cần URL endpoint `https://...` (`WolvesvilleAuthorizedTestFeedURL`), token/header xác thực, và tài khoản phòng test.
2. **[P1 — Medium] Thiếu cơ chế Auto-Refresh khi `SHOW ALL HIDDEN ROLES = ON`:** `HiddenRolesManager` hiện chỉ refresh khi người dùng bấm nút `Refresh`. Sau khi có endpoint, cần bổ sung timer an toàn (chỉ chạy khi `showAllPlayerRoles == YES` và đang mở tab `TEST`, tự dừng khi `OFF` hoặc đóng panel).
3. **[P2 — Low] Dead code trên đĩa:** `Source/HiddenRolesTestService.h/.m` không còn được dùng trong `Makefile` hay `AdsControlLifecycle.m`, cần dọn dẹp khi chốt release.
4. **[P2 — Low] `AdsStatusPresenter.updateAdStatus:` không còn caller:** Có thể đơn giản hóa hoặc cập nhật lại khi có Ads Test API thật.
5. **[P1 — Pending Device] Chưa kiểm thử trên iPhone thật:** Cần tải artifact từ run `48111415458`, ký vào IPA bằng ESign, chạy trên iPhone thật để xác minh UI Dark/Light, Settings persistence, Launcher và không crash màn hình Login.

---

## 8. Kết luận chính xác về mức độ hoàn thành

- **Kiến trúc, UI 5 tab, Theme Đen/Trắng, Settings persistence, Validator/Repository, và ARM64 Theos Build:** **Đạt ở mức Source Code + Python Unit Tests + CI Build**.
- **Hai chức năng cốt lõi trên môi trường thực tế (`Ads Control` và `SHOW ALL HIDDEN ROLES`):** **CHƯA THỂ XÁC NHẬN HOẠT ĐỘNG (`BLOCKED` + `DEVICE TEST NOT PERFORMED`)** vì thiếu nguồn dữ liệu kiểm thử được Wolvesville cấp quyền, thiếu Ads Test API, và chưa chạy kiểm thử trực tiếp trên iPhone thật.
