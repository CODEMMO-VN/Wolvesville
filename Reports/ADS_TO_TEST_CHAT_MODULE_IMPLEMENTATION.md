# ADS TO TEST & CHAT MODULE IMPLEMENTATION REPORT

**Repository:** `CODEMMO-VN/Wolvesville` (`main`)
**Implementation Commit:** `4f200a1` (pushed to `origin/main`)
**Target Game:** Wolvesville `5.41.1874` (`com.Heallios.WerewolvesVoiceOnline`, build `54101874`)

---

## 1. Những File Đã Chỉnh Sửa & Tạo Mới

### Tạo mới (`Source/`):
- `Source/SpamChatModels.h` / `Source/SpamChatModels.m`
- `Source/SpamChatManager.h` / `Source/SpamChatManager.m`
- `Source/SpamChatSectionView.h` / `Source/SpamChatSectionView.m`

### Chỉnh sửa:
- `Source/AdsControlPanel.h` / `Source/AdsControlPanel.m`
- `Source/AdsControlLifecycle.m`
- `Source/Il2CppRuntimeBridge.h` / `Source/Il2CppRuntimeBridge.m`
- `Makefile` (thêm `SpamChatModels.m`, `SpamChatManager.m`, `SpamChatSectionView.m` vào `AdsControl_FILES`)
- `Tests/test_adscontrol_logic.py` (cập nhật assertion từ `Official RemoveAds:` sang `AdsControl` / `Control ad display`)
- `Tests/test_spam_chat_feasibility.py` (bổ sung `test_10_source_wiring_ads_to_test_and_chat_tab`)

---

## 2. Cách Di Chuyển AdsControl

- Giữ nguyên thuộc tính `adsControlSwitch` và callback `onAdsControlToggleChanged` trong `AdsControlPanel.m`.
- Giữ nguyên hoàn toàn `AdsControlSettings`, key lưu `NSUserDefaults`, `AdsEntitlementService`, và logic chặn quảng cáo trong `Il2CppRuntimeBridge.m`.
- Di chuyển `adsControlSwitch` từ tab `Ads` cũ sang đầu `testPage` (`buildTestPageWithWidth:...`).

---

## 3. Cách Thu Gọn AdsControl Trong TEST

- Thay card lớn cũ (`232pt`) bằng một hàng nhỏ gọn (`48pt`) ở đầu tab `TEST`:
  - Tiêu đề: `AdsControl`
  - Mô tả ngắn: `Control ad display`
  - Công tắc `UISwitch` bên phải (`adsControlSwitch`, scale `0.76`)
- Không thêm nút phụ, không mô tả dài, không đổi key lưu trữ; các section `MiscSectionView`, `F002OutToHomeSectionView`, `AnonymousIdentitySectionView` được dịch xuống `54pt` (`contentSize` tab `TEST` = `578pt`).

---

## 4. Những Component Ads Cũ Đã Được Thay Thế

- Đổi tên tab 2 trong `UISegmentedControl` từ `@"Ads"` thành `@"CHAT"` (giữ nguyên 5 tab `Dash`, `Set`, `CHAT`, `Logs`, `TEST`).
- Loại bỏ `buildAdsPageWithWidth:`, `_adsPage`, `_entitlementLabel`, `_adsTestStatusLabel`, `_detailLabel`, `_refreshButton` khỏi `AdsControlPanel.m`.
- Thay bằng `buildChatPageWithWidth:cardW:pad:spamChatManager:` và `_chatPage` chứa `SpamChatSectionView`.

---

## 5. Kiến Trúc Module `SpamChat`

- **`SpamChatModels`:** Định nghĩa `SpamChatStatus` (`Idle`, `Running`, `Completed`, `Stopped`, `Rejected`), `SpamChatDeliveryStage` (`None`, `ClientCreated`, `Dispatched`, `ServerConfirmed`), `SpamChatRuntimeSnapshot`, và giới hạn cứng `kSpamChatMinRepeatCount = 1`, `kSpamChatMaxRepeatCount = 20`, `kSpamChatMinIntervalSec = 1.0`, `kSpamChatMaxIntervalSec = 30.0`.
- **`SpamChatManager`:** Quản lý một `sendTimer` và `confirmTimer` duy nhất (luôn invalidate trước khi tạo mới), tự dừng và dọn timer khi: tắt module, bấm `Stop`, thoát trận, về Home/Lobby, mất kết nối `_realtimeConnectionState`, controller bị hủy/thay thế (`lockedControllerPtr`), app vào background (`App Backgrounded`), hoặc app thoát (`App Terminating`).
- **`SpamChatSectionView`:** UI gọn trong tab `CHAT` gồm Toggle ON/OFF, `UITextField` Message Content, stepper `-`/`+` cho Repeat Count (`1..20`), `UISlider` ngang cho Interval (`1.0s..30.0s`) hiển thị giá trị trực tiếp, Progress (`confirmedCount / repeatCount | Status`), dòng trạng thái chi tiết và nút `Stop` (không emoji).

---

## 6. Luồng Gửi và Nhận Chat (`5.41.1874`)

1. `Il2CppRuntimeBridge.captureSpamChatSnapshotForMessage:` kiểm tra trên main thread: `InGameDataAdmin` tồn tại, `!isQuitting`, `gameStage` trong `3..7`, `_realtimeConnectionState` là `2` (`ConnectIntentCompleted`) hoặc `4` (`Reconnected`), `InGameChatLogController` và `GameMiscController` còn sống, và `PlayerControllerMine.playerData.seatIdx >= 0`.
2. `Il2CppRuntimeBridge.dispatchSpamChatMessage:expectedControllerPtr:reasonOut:` xác minh lại trạng thái + con trỏ `InGameChatLogController` khớp `lockedControllerPtr`, sau đó gọi `GameMiscController.OnSendChatMessageClicked(Il2CppString*)` (đi qua kiểm tra quyền channel/role của game -> `InGameController.OnRequestSendChatInGame` -> `RealTimeManagerPortal.SendChatMessage` -> `ClientOpCode.ActionSendMessage = 13`).
3. Phản hồi từ server về qua `RealTimeManagerPortal.ResponseChatMessage` -> `CreateMessageLog` -> `InGameChatLogController.AddChatLogInGame` cập nhật `_lsMessageViewData`.

---

## 7. Cơ Chế Đếm Số Lần Được Server Xác Nhận

- Không tăng `confirmedCount` ngay khi gọi hàm gửi (`dispatchedCount` tách riêng khỏi `confirmedCount`).
- Trước khi bắt đầu, `SpamChatManager` ghi nhận `baselineMatchingCount` trong `InGameChatLogController._lsMessageViewData` cho cặp `(localSeatIndex, messageContent)`.
- Sau mỗi lần dispatch, `confirmTimer` (`0.25s`) kiểm tra lại `_lsMessageViewData`; chỉ khi `matchingMessageCount >= baselineMatchingCount + confirmedCount + 1` thì mới tăng `confirmedCount` và cập nhật `lastDeliveryStage = SpamChatDeliveryStageServerConfirmed`.
- Nếu quá `4.0s` (`kSpamChatConfirmTimeoutSec`) không nhận được xác nhận từ server (ví dụ bị rate-limit hoặc từ chối), module chuyển sang `SpamChatStatusRejected` và dừng ngay lập tức.

---

## 8. Kết Quả Test (`STATIC VERIFIED` + `UNIT TEST VERIFIED`)

Chạy trực tiếp sau lần chỉnh sửa code cuối cùng:
- `python Tests/static_audit.py`:
  - `STATIC_AUDIT files=58 checks=274 errors=0` (`STATIC VERIFIED`)
- `python Tests/test_adscontrol_logic.py`:
  - `Ran 64 tests in 0.038s` -> `OK` (`UNIT TEST VERIFIED`)
- `python Tests/test_spam_chat_feasibility.py`:
  - `Ran 10 tests in 0.009s` -> `OK` (`UNIT TEST VERIFIED`)
- `python Tests/test_deep_gameplay_audit.py`:
  - `Ran 12 tests in 0.003s` -> `OK` (`UNIT TEST VERIFIED`)

---

## 9. Kết Quả Build ARM64

- Commit `4f200a1` đã được push lên `origin/main` (`https://github.com/CODEMMO-VN/Wolvesville.git`).
- **Trạng thái kiểm tra CI (`BUILD VERIFIED`):** `UNVERIFIED` trong phiên này vì subagent trình duyệt gặp giới hạn quota (`RESOURCE_EXHAUSTED code 429`) và repository GitHub ở chế độ private không truy vấn được qua API ẩn danh. Người dùng có thể kiểm tra trực tiếp run cho commit `4f200a1` tại tab GitHub Actions.

---

## 10. Những Phần Chưa Xác Minh Runtime (`UNVERIFIED` / `DEVICE VERIFIED`)

- `RUNTIME VERIFIED`: Chưa chạy thử trên thiết bị/staging cho commit `4f200a1` (chưa xác minh thực tế độ trễ echo từ server `ResponseChatMessage` và ngưỡng rate-limit của server `5.41.1874`).
- `DEVICE VERIFIED`: Chưa cài đặt và thao tác menu trực tiếp trên iPhone thật.
