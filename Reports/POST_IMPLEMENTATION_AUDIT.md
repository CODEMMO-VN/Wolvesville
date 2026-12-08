# POST-IMPLEMENTATION AUDIT REPORT — ADS CONTROL & HIDDEN ROLES
**Project:** `AdsControl.dylib` (Workspace: `C:\Users\ADMIN\Downloads\GAME\TEST`)  
**Target Game:** Làng Sói `5.40.1196` (`com.Heallios.WerewolvesVoiceOnline`)  
**Audit Commit:** `d0f612f` (`origin/main`)  
**Latest Verified CI Build:** GitHub Actions Run `48110722586` (`status=completed`, `conclusion=success`)

---

## 1. Tổng quan trạng thái dự án

| Hạng mục | Trạng thái | Bằng chứng | Ghi chú |
|---|---|---|---|
| **Ads Control** | **PARTIAL / BLOCKED** | `AdsEntitlementService.m`, `AdsControlPanel.m`, `test_adscontrol_logic.py` | Công tắc ON/OFF, tách trạng thái thật/test, lưu `NSUserDefaults`, giải thích lỗi rõ ràng (**Unit Tested**). Điều khiển quảng cáo thật bị **BLOCKED** do thiếu API/entitlement bridge từ Wolvesville. |
| **Hidden Roles** | **PARTIAL / BLOCKED** | `HiddenRolesManager.m`, `PlayerRoleRepository.m`, `RoleDataValidator.m`, `TestDataProvider.m`, `AdsControlPanel.m` | Công tắc `Show All Player Roles ON/OFF`, tách `isLocalPlayer`, snapshot sync, validator `UNKNOWN/STALE/ERROR`, tìm kiếm (**Unit Tested**). Dữ liệu trận thật bị **BLOCKED — MISSING AUTHORIZED DATA SOURCE**. |
| **Dark Theme** | **PARTIAL** | `AdsOverlayTheme.m`, `AdsControlPanel.m`, `AdsFloatingLauncher.m` | Matrix Hub `#0B0B0C` / `#141416` / `#FFFFFF`, không cyan/gold/gradient/emoji (**Source Code Verified + Build Verified**; chưa test trên iPhone thật). |
| **Light Theme** | **PARTIAL** | `AdsOverlayTheme.m`, `AdsControlPanel.m`, `AdsFloatingLauncher.m` | Matrix Hub `#FFFFFF` / `#F2F2F4` / `#111113`, chuyển đổi tức thời & lưu `NSUserDefaults` (**Unit Tested + Build Verified**; chưa test trên iPhone thật). |
| **Launcher** | **PARTIAL** | `AdsFloatingLauncher.m`, `AdsFloatingDragHandler.m`, `AdsControlLifecycle.m` | Nút nổi đơn, Safe Area clamp, kéo thả, lưu vị trí chuẩn hóa, tự gắn lại khi `keyWindow` đổi (**Unit Tested + Build Verified**; chưa test trên iPhone thật). |
| **Settings** | **PARTIAL** | `AdsFloatingPositionStore.m`, `AdsControlPanel.m`, `AdsControlLifecycle.m` | Lưu `launcherVisible`, `launcherSize`, `menuOpacity`, `themeMode`, `adsControlEnabled`, `showAllPlayerRoles` (**Unit Tested + Build Verified**; chưa test trên iPhone thật). |
| **Logs** | **PARTIAL** | `AdsDiagnosticLogger.m`, `HiddenRolesLogger.m`, `AdsControlPanel.m` | Ring buffer 60 dòng, `syncQueue` thread-safe, phân tách `[INIT]/[ADS]/[SETTINGS]/[TEST]/[TEST_ERR]`, Copy/Clear Logs (**Unit Tested + Build Verified**). |
| **ARM64 Build** | **PASS** | Run `48110722586` (`d0f612f`), `AdsControl-iOS-ARM64-Theos` (`235,385` bytes) | Compile sạch bằng Theos ARM64 với `-Werror`, không lỗi linker/dependency. |
| **iPhone Runtime** | **NOT TESTED** | `DEVICE TEST NOT PERFORMED` | Không có máy iPhone gắn trực tiếp trong phiên làm việc Windows này. |

---

## 2. Danh sách file đã kiểm tra

- `Source/AdsOverlayTheme.h`, `Source/AdsOverlayTheme.m`
- `Source/AdsFloatingPositionStore.h`, `Source/AdsFloatingPositionStore.m`
- `Source/AdsFloatingLauncher.h`, `Source/AdsFloatingLauncher.m`
- `Source/AdsFloatingDragHandler.h`, `Source/AdsFloatingDragHandler.m`
- `Source/AdsEntitlementService.h`, `Source/AdsEntitlementService.m`
- `Source/AdsStatusPresenter.h`, `Source/AdsStatusPresenter.m`
- `Source/AdsDiagnosticLogger.h`, `Source/AdsDiagnosticLogger.m`
- `Source/HiddenRolesModels.h`, `Source/HiddenRolesModels.m`
- `Source/HiddenRolesLogger.h`, `Source/HiddenRolesLogger.m`
- `Source/RoleDataValidator.h`, `Source/RoleDataValidator.m`
- `Source/PlayerRoleRepository.h`, `Source/PlayerRoleRepository.m`
- `Source/MatchStateTracker.h`, `Source/MatchStateTracker.m`
- `Source/TestDataProvider.h`, `Source/TestDataProvider.m`
- `Source/HiddenRolesPresenter.h`, `Source/HiddenRolesPresenter.m`
- `Source/HiddenRolesManager.h`, `Source/HiddenRolesManager.m`
- `Source/AdsControlPanel.h`, `Source/AdsControlPanel.m`
- `Source/AdsControlLifecycle.h`, `Source/AdsControlLifecycle.m`
- `Source/AdsControlEntry.mm`, `Makefile`, `Build/build_manifest.json`, `Build/build_adscontrol.sh`, `Tests/static_audit.py`, `Tests/test_adscontrol_logic.py`

## 3. Danh sách file đã sửa trong lần triển khai trước (`d6ccc64`) & sau kiểm toán (`5d90425`, `d0f612f`)

- **Lần triển khai `d6ccc64` (18 files):** `AdsOverlayTheme.*`, `AdsFloatingPositionStore.*`, `AdsFloatingLauncher.*`, `AdsEntitlementService.*`, `HiddenRolesModels.*`, `TestDataProvider.m`, `HiddenRolesPresenter.m`, `HiddenRolesManager.*`, `AdsControlPanel.*`, `AdsControlLifecycle.m`, `Tests/test_adscontrol_logic.py`.
- **Sửa lỗi sau kiểm toán (`5d90425` + `d0f612f`):**
  1. `AdsControlPanel.m` + `AdsStatusPresenter.h` + `AdsControlLifecycle.m`: khôi phục dòng `Last Check` ở tab `Dash` và cập nhật timestamp sau khi verify entitlement.
  2. `PlayerRoleRepository.h/.m` + `HiddenRolesManager.m`: bổ sung `replaceRecords:forMatchId:` để xóa người chơi rời trận khi đồng bộ snapshot mới trong cùng trận.
  3. `AdsDiagnosticLogger.m`: đưa `[strongSelf currentTimestamp]` vào trong `dispatch_async(self.syncQueue, ...)` để đảm bảo thread-safe.
  4. `AdsControlPanel.m`: ẩn số lượng Verified/Unknown ở tab `TEST` (`Players: Hidden (Switch OFF)`) khi `Show All Player Roles` đang `OFF`.

---

## 4. Kết quả kiểm toán từng khu vực (Mục 4–9)

- **Ads Control:** Công tắc `Ads Control ON/OFF` lưu `NSUserDefaults`, tách rõ `Actual Status` (`Unavailable` — do game quản lý qua `DataAdmin` / PlayFab) và `Test Status` (`Test Mode: OFF` vs `Test Mode: Blocked (No Ads Test API)`). Không có code giả mạo giao dịch hay hook trái phép.
- **Hidden Roles:** Công tắc `Show All Player Roles ON/OFF` ẩn danh sách & chi tiết khi `OFF` mà không xóa dữ liệu session trong `PlayerRoleRepository`; khi `ON` hỗ trợ tìm kiếm, phân biệt `[YOU]` vs người chơi khác, giữ `UNKNOWN` khi thiếu dữ liệu. Hiện bị **BLOCKED — MISSING AUTHORIZED DATA SOURCE** (chưa cấu hình `WolvesvilleAuthorizedTestFeedURL` / `HiddenRolesAuthorizedFeedURL`).
- **Dark / Light Theme:** Chỉ có 2 chế độ `#0B0B0C`/`#141416`/`#FFFFFF` (Dark) và `#FFFFFF`/`#F2F2F4`/`#111113` (Light), chuyển tức thời bằng `applyTheme` trên cả `AdsControlPanel` và `AdsFloatingLauncher`, lưu qua `NSUserDefaults`.
- **Settings & Launcher:** `AdsControlSettings` lưu trực tiếp vào `NSUserDefaults`; `AdsControlLifecycle` gắn 1 `overlayRoot` duy nhất vào `keyWindow` và tự gắn lại nếu `keyWindow` thay đổi.
- **Dash & Logs:** `Dash` có đủ 6 dòng (`Version`, `Initialization`, `Runtime`, `Connection`, `Last Check`, `Diagnostics`); `Logs` giới hạn 60 dòng trong serial `syncQueue`, không crash khi log dài.
- **Kiến trúc & Code:** Đã kiểm tra retain cycle (`__weak typeof(self)` trong toàn bộ block), thread-safety (`dispatch_queue_t` cho repository & logger), và `NSNotificationCenter` `removeObserver:` trong `dealloc`. `static_audit.py`: `files=38 checks=165 errors=0`.

---

## 5. Bảng kiểm thử bắt buộc (Test Cases)

| ID | Chức năng | Kiểm tra | Kết quả | Bằng chứng / Ghi chú |
|---|---|---|---|---|
| **ADS-01** | Ads | Chuyển ON | **BLOCKED** | UI & state chuyển ON, nhưng `AdsEntitlementService` báo `Test Mode: Blocked (No Ads Test API)` do thiếu API từ Wolvesville. |
| **ADS-02** | Ads | Chuyển OFF | **PASS (Unit)** | `test_ads_control_toggle_never_spoofs_entitlement`; reset `testStatusText` về `Test Mode: OFF`. |
| **ADS-03** | Ads | Không có quyền/API | **PASS (Unit)** | Hiển thị rõ `Requires Wolvesville authorized test API/entitlement bridge. Never spoofed.` |
| **ROLE-01** | Hidden Roles | Chuyển ON | **BLOCKED** | **BLOCKED — MISSING AUTHORIZED DATA SOURCE** (`WolvesvilleAuthorizedTestFeedURL` chưa cấp). |
| **ROLE-02** | Hidden Roles | Chuyển OFF | **PASS (Unit)** | `test_show_all_player_roles_toggle_hides_ui_preserves_session`. |
| **ROLE-03** | Hidden Roles | Nhiều người chơi | **PASS (Unit)** | `test_large_list_and_search_filter` (200 players), `test_player_leave_and_application_restart_isolation`. |
| **ROLE-04** | Hidden Roles | Dữ liệu không hợp lệ | **PASS (Unit)** | `test_invalid_data_marks_error`, `test_missing_and_unknown_roles_never_promoted_to_verified`. |
| **ROLE-05** | Hidden Roles | Không có nguồn dữ liệu | **PASS (Unit)** | `test_empty_list_and_provider_unavailable`; hiển thị `Unavailable` / `Unknown`. |
| **THEME-01** | Theme | Dark -> Light | **PASS (Unit)** / **NOT TESTED (Device)** | `test_theme_dark_light_persistence_and_reset` + `applyTheme` trong `AdsControlPanel.m`. |
| **THEME-02** | Theme | Light -> Dark | **PASS (Unit)** / **NOT TESTED (Device)** | `test_theme_dark_light_persistence_and_reset` + `applyTheme` trong `AdsControlPanel.m`. |
| **THEME-03** | Theme | Khởi động lại | **PASS (Unit)** / **NOT TESTED (Device)** | Lưu qua `NSUserDefaults` (`com.heallios.adscontrol.themeMode`). |
| **SET-01** | Settings | Thay đổi Launcher | **PASS (Unit)** / **NOT TESTED (Device)** | `test_settings_clamping_and_reset`, `test_safe_area_portrait_notch`. |
| **SET-02** | Settings | Khởi động lại | **PASS (Unit)** / **NOT TESTED (Device)** | Đọc/ghi trực tiếp `NSUserDefaults` trong `AdsControlSettings`. |
| **LOG-01** | Logs | Thao tác chức năng | **PASS (Unit)** | `test_diagnostic_ring_buffer_cap` + `[INIT]/[ADS]/[SETTINGS]/[TEST]/[TEST_ERR]`. |
| **RUNTIME-01** | Runtime | Mở/đóng menu | **NOT TESTED** | `DEVICE TEST NOT PERFORMED`. |
| **BUILD-01** | Build | Theos ARM64 | **PASS** | Run `48110722586` (`d0f612f`), artifact `AdsControl-iOS-ARM64-Theos` (`235,385` bytes). |

---

## 6. Kết quả Build ARM64, Lỗi còn tồn tại, Thành phần BLOCKED & Artifact

- **Kết quả Build ARM64:** GitHub Actions Run `48110722586` (commit `d0f612f`) — `status=completed`, `conclusion=success`.
- **Kiểm thử trên iPhone:** `DEVICE TEST NOT PERFORMED` (chưa cài `.dylib` lên iPhone vật lý).
- **Lỗi còn tồn tại sau kiểm toán:** Không còn lỗi compiler/static audit (`errors=0`, 21/21 unit tests OK). Còn 1 file cũ `Source/HiddenRolesTestService.h/.m` vẫn giữ lại trên đĩa (không còn link trong `Makefile`) để bảo toàn lịch sử theo quy tắc dự án.
- **Thành phần bị BLOCKED:**
  1. **Ads Control (Real Ad Blocking / Test Override):** Thiếu API/entitlement bridge hợp lệ từ Wolvesville.
  2. **Hidden Roles (Live Match Feed):** Thiếu `WolvesvilleAuthorizedTestFeedURL` & token từ Wolvesville.
  3. **iPhone Runtime Validation:** Thiếu thiết bị iOS cài đặt và chạy kiểm thử trực tiếp.
- **Artifact thực tế:** GitHub Actions Artifact **`AdsControl-iOS-ARM64-Theos`** (`235,385` bytes, `expired=false`) tại `https://github.com/CODEMMO-VN/Wolvesville/actions/runs/48110722586`.
- **Git Commit cuối cùng của code:** `d0f612f` (`origin/main`).
