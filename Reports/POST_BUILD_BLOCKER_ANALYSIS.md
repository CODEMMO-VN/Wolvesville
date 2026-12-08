# POST-BUILD INVESTIGATION — EXPLAIN ALL BLOCKED FEATURES
**Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST`  
**Code Commit:** `3ed840b` (`origin/main`)  
**GitHub Actions Run:** `48117761901` (`status=completed`, `conclusion=success`)  
**Artifact:** `AdsControl-iOS-ARM64-Theos` (`256,000` bytes, `expired=false`)

---

## 1. Phân loại & Điều tra Từng Chức năng (10 Câu hỏi cốt lõi)

| Chức năng | Phân loại Chính xác | Source & Controller đã gọi? | Runtime Consumer & Kết nối Game | Điều kiện Chặn (Exact Blocker) | Phần kiểm tra độc lập vs Thiết bị/Staging |
|---|---|---|---|---|---|
| **Ads Control** | `CODE_COMPLETE`, `RUNTIME_INTEGRATED` (UI/Prefs), `DEVICE_TEST_REQUIRED`, `EXTERNAL_API_REQUIRED` | `AdsControlPanel` → `AdsEntitlementService.verifyWithCompletion:` (`AdsControlLifecycle.m:261`) | `NWPathMonitor` kiểm tra mạng thật; **chưa nối** vào `DataAdmin` / PlayFab API | `AdsEntitlementService.m:100` trả `AdsEntitlementErrorNoServerBridge` (`Test Mode: Blocked (No Ads Test API)`) | Độc lập: state/network logic (`26` tests). Thiết bị: UI & `NWPathMonitor`. Staging: cần Ads Test API từ Wolvesville. |
| **Hidden Roles** | `CODE_COMPLETE`, `RUNTIME_INTEGRATED` (UI/Repo/Validator), `DEVICE_TEST_REQUIRED`, `EXTERNAL_API_REQUIRED`, `STAGING_REQUIRED` | `HiddenRolesSectionView` → `HiddenRolesManager.refreshTestDataWithCompletion:` → `TestDataProvider` | Đã có `NSURLSession` + JSON parser + `RoleDataValidator` + `PlayerRoleRepository`; **chưa có URL nguồn thật** | `TestDataProvider.m:27,30,108`: `WolvesvilleAuthorizedTestFeedURL` (`Info.plist`) & `HiddenRolesAuthorizedFeedURL` (`NSUserDefaults`) đều rỗng → trả `Unavailable` & `@[]` | Độc lập: validator/repo/12 GangCodes/match-end purge. Thiết bị: bảng `Player \| Role` & search. Staging: cần test feed & accounts. |
| **Voice Chat Khi Chết** | `CODE_COMPLETE` (state/guard), `RUNTIME_INTEGRATED` (UI/Prefs), `DEVICE_TEST_REQUIRED`, `STAGING_REQUIRED` | `MiscSectionView` → `MiscManager.setVoiceWhenDeadEnabled:` → `MiscVoiceWhenDeadController.applyEnabled:` | **Chưa nối** vào `RealTimeManagerPortal.UpdateHellChannelPatch` hoặc `WwvVoiceClient` | `MiscVoiceWhenDeadController.m:28-31`: chưa có staging SFU voice bridge; không vượt quyền kênh Ma/Hell | Độc lập: state & `MiscSettings`. Thiết bị: UI switch. Staging: cần staging SFU voice test bridge. |
| **Voice Chat Khi Bị Câm** | `CODE_COMPLETE` (state/guard), `RUNTIME_INTEGRATED` (UI/Prefs), `DEVICE_TEST_REQUIRED`, `STAGING_REQUIRED` | `MiscSectionView` → `MiscManager.setVoiceWhenMutedEnabled:` → `MiscVoiceWhenMutedController.applyEnabled:` | **Chưa nối** vào `BlockVoiceMuteController` hoặc `WwvVoiceConfig.MutedUplink` | `MiscVoiceWhenMutedController.m:30-32`: không vượt moderation/SFU mute; chưa có staging voice bridge | Độc lập: state & `MiscSettings`. Thiết bị: UI switch. Staging: cần staging SFU mute test bridge. |
| **`IdxTo` (`seatIdxTo`)** | `CODE_COMPLETE` (clamping/prefs), `RUNTIME_INTEGRATED` (vào `MiscThrowItemController`), `DEVICE_TEST_REQUIRED`, `STAGING_REQUIRED` | `MiscSectionView` → `MiscManager.setIdxToSeatIndex:` → `MiscIdxToController.updateSeatIdxTo:` | Truyền `clamped` (`1..16`) vào `MiscThrowItemController.applyEnabled:targetSeatIdx:` (`MiscManager.m:40-44`) | Chưa có consumer gửi gói `SendThrowItem` thật vì `MiscThrowItemController` đang thiếu staging throw endpoint | Độc lập: clamping `1..16` & đồng bộ detail. Thiết bị: slider UI & persistence. Staging: cần staging Throw endpoint. |
| **Spam Throw Item** | `CODE_COMPLETE` (guard/stop), `RUNTIME_INTEGRATED` (UI/MatchEnd/Dealloc), `DEVICE_TEST_REQUIRED`, `STAGING_REQUIRED` | `MiscSectionView` → `MiscManager.setSpamThrowEnabled:` → `MiscThrowItemController.applyEnabled:targetSeatIdx:` | Tự dừng qua `HiddenRolesManager.onMatchEnded` (`AdsControlPanel.m:309`) & `dealloc` (`AdsControlLifecycle.m:96`); **chưa nối** `SendThrowItem` | `MiscThrowItemController.m:30-32`: chưa có staging throw API; từ chối gửi spam lên production hoặc giả mạo `ItemThrow.owned` | Độc lập: stop-on-match-end & dealloc. Thiết bị: UI switch. Staging: cần staging Throw API + test inventory. |

---

## 2. Điều tra Chi tiết 5 External Dependencies

| Dependency | File / Class / Method / Dòng code phụ thuộc | Trạng thái tích hợp hiện tại |
|---|---|---|
| **Ads Test API / `DataAdmin`** | `Source/AdsEntitlementService.m` → `verifyWithCompletion:` (dòng `99-103`, `AdsEntitlementErrorNoServerBridge`) | **Placeholder có kiểm soát:** Đã chạy `NWPathMonitor` kiểm tra mạng thật, nhưng không móc nối `DataAdmin::IsAllowShowInterstitialAds` hay giả mạo `PlayFabCustomDataKey.RemoveAds`; cần API/entitlement bridge hợp lệ từ Wolvesville. |
| **`WolvesvilleAuthorizedTestFeedURL`** | `Source/TestDataProvider.m` → `initWithLogger:` (dòng `25-31`) & `fetchAuthorizedTestSnapshotWithCompletion:` (dòng `108-159`) | **Đã tích hợp HTTPS + JSON parser đầy đủ:** Đọc `Info.plist` (`WolvesvilleAuthorizedTestFeedURL`) hoặc `NSUserDefaults` (`HiddenRolesAuthorizedFeedURL`), gọi `NSURLSession`, xử lý `401/403`, lỗi mạng, JSON invalid, và map đủ `players[]` + `gangCode` + `roleAbility` + `roleStatus`. Chỉ thiếu URL thật. |
| **Staging Test Accounts** | Phục vụ xác thực và tạo trận nhiều người chơi để `WolvesvilleAuthorizedTestFeedURL` trả snapshot | **Chưa có (External):** Cần Wolvesville cấp tài khoản & phòng đấu staging. |
| **Staging Voice Bridge** | `Source/MiscVoiceWhenDeadController.m` (`applyEnabled:`, dòng `28-31`) & `Source/MiscVoiceWhenMutedController.m` (`applyEnabled:`, dòng `30-32`) | **Guard-only (chưa có staging client):** Chỉ quản lý trạng thái `Disabled/Unavailable` và log `[MISC]`; chưa có adapter gọi `WwvVoiceClient` / staging SFU vì không được vượt quyền phòng thoại hoặc moderation mute. |
| **Staging Throw Bridge** | `Source/MiscThrowItemController.m` (`applyEnabled:targetSeatIdx:`, dòng `30-32`) & `Source/MiscIdxToController.m` (`1..16`) | **Guard-only (chưa có staging sender):** Nhận `seatIdxTo` từ `MiscManager`, tự dừng khi `Match Ended`/`Session Cleared`/`Dealloc`; chưa gửi `RealTimeManagerPortal.SendThrowItem` lên production. |

---

## 3. Xác minh Artifact (`48117761901` / commit `3ed840b`)

- **Metadata CI xác minh trực tiếp qua `api.github.com`:**
  - `id`: `48117761901`, `head_sha`: `3ed840b`, `status`: `completed`, `conclusion`: `success`.
  - Artifact: **`AdsControl-iOS-ARM64-Theos`** (`size_in_bytes = 256,000`, `expired = false`).
- **Cấu hình build đã xác minh trong repo:**
  - `Makefile`: `TARGET := iphone:clang:latest:14.0`, `ARCHS := arm64`, `AdsControl_FILES` chứa đủ **19 file** `.m/.mm` (Core + Ads + HiddenRoles + Misc), `AdsControl_FRAMEWORKS = UIKit Foundation QuartzCore CoreGraphics Network`, `AdsControl_CFLAGS = -fobjc-arc -fvisibility=hidden -O2 -Wall -Wno-unused-parameter`.
  - `.github/workflows/build-ios-adscontrol.yml`: đóng gói `AdsControl.dylib`, `AdsControl.deb`, `Reports/SHA256SUMS_CI.txt` và `Logs/`.
- **Giới hạn xác minh artifact từ máy Windows:**
  - Đường dẫn `archive_download_url` của GitHub Actions yêu cầu đăng nhập/token nên không tải trực tiếp `.zip` về máy Windows qua API ẩn danh để chạy `otool`/`nm` trên file `.dylib` của run `48117761901` (tuy nhiên build exit code 0 ở Step 4 đã chạy `file ./AdsControl.dylib` và `sha256sum` trên Ubuntu).
  - **Build PASS không phải Runtime PASS:** `.dylib` chưa được cài lên iPhone thật để chạy `dyld` load & kiểm thử giao diện trực tiếp.

---

## 4. Điều kiện cụ thể để nghiệm thu trên thiết bị & trong game

1. **Mở khóa Device Verification (`10/10` UI/Core):** Tải artifact `AdsControl-iOS-ARM64-Theos` từ `https://github.com/CODEMMO-VN/Wolvesville/actions/runs/48117761901`, tiêm `AdsControl.dylib` vào IPA bằng ESign, cài lên iPhone thật, xác minh không crash màn hình Login, kiểm tra Launcher, 5 tab, Dark/Light Theme, Settings persistence và Logs.
2. **Mở khóa In-Game Verification (Staging):** Cần Wolvesville cung cấp:
   - `WolvesvilleAuthorizedTestFeedURL` (`https://...`) + token & staging test accounts (mở khóa **Hidden Roles**).
   - Authorized Ads Test API / entitlement bridge (mở khóa **Ads Control**).
   - Staging Voice SFU test bridge & Throw Item staging endpoint (mở khóa **Misc 01–04**).
