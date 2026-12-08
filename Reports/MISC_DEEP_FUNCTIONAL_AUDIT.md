# DEEP FUNCTIONAL AUDIT — 4 MISC FEATURES
**Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST`  
**Git Commit Audited:** `f8b53eb` (`main`, code refactor @ `4fcd09a`)  
**Verified ARM64 CI Build:** GitHub Actions Run `48116132567` (`status=completed`, `conclusion=success`, artifact `AdsControl-iOS-ARM64-Theos`, `255,174` bytes)

---

## 1. Xác nhận Kiến trúc Module (Section 2)

| Thành phần | Trạng thái thực tế | Bằng chứng |
|---|---|---|
| `MiscManager` | Có thật, khởi tạo trong `AdsControlLifecycle` | `AdsControlLifecycle.m:150` (`[[MiscManager alloc] init]`) |
| `MiscModels` & `MiscSettings` | Có thật, độc lập hoàn toàn với Ads & HiddenRoles | `MiscModels.h/.m`, `MiscSettings.h/.m` (`com.heallios.adscontrol.misc.*`) |
| 4 Controller riêng | Có thật (`MiscVoiceWhenDeadController`, `MiscVoiceWhenMutedController`, `MiscIdxToController`, `MiscThrowItemController`) | Khởi tạo trong `MiscManager.m:17-20`, đưa vào `Makefile`, `build_manifest.json`, `build_adscontrol.sh` |
| `MiscSectionView` | Tự quản UI, `applyTheme`, `render` và handlers | `MiscSectionView.m` gọi thẳng `MiscManager` |
| `AdsControlPanel.m` / `AdsControlLifecycle.m` | Không còn logic nghiệp vụ Misc | `AdsControlPanel.m` chỉ mount `MiscSectionView` và chuyển tiếp `onSessionCleared` |
| Circular Dependency / Dead Code | Không có circular dependency; `MiscTestController` cũ đã xóa ở `4fcd09a` | `static_audit.py`: `files=56 checks=241 errors=0` |

---

## 2. Audit Chi tiết Từng Chức năng

### A. Chức năng 01 — `Voice Chat Khi Chết`

- **Mục đích ban đầu:** Kiểm thử hành vi kênh thoại khi người chơi chết trong trận (phân biệt local audio, voice connection, quyền kênh SFU từ server và death state).
- **Logic gốc tìm thấy trong game (`global-metadata.dat`):**
  - `PlayerController` (`Type[2741]`): `get_isDead` / `set_isDead`.
  - `GameMiscController` (`Type[4165]`): `_goFxMeDead`, `_goJoinMicMine`, `CheckShowMic`.
  - `RealTimeManagerPortal` (`Type[4023]`): `UpdateHellChannelPatch` (chuyển kênh Ma/Hell khi chết).
  - `Wwv.Voice.Internal.WwvVoiceClient` (`Type[23043]`): `CurrentRoom`, `MutedUplink`, `SetMuted`.
- **Logic implementation hiện tại (`MiscVoiceWhenDeadController.m`):**
  - `applyEnabled:NO` → `status = MiscFeatureStatusDisabled`, `detail = @"Disabled (Follows server UpdateHellChannelPatch)"`.
  - `applyEnabled:YES` → `status = MiscFeatureStatusUnavailable`, `detail = @"Unavailable (Requires authorized staging voice bridge)"`.
  - **Không** đọc `_isDead` của game, **không** nối `MatchStateTracker`, **không** tự đổi kênh SFU.
- **Sơ đồ luồng:**
  `MiscSectionView (voiceDeadSwitch)` → `handleVoiceDeadChanged:` → `MiscManager.setVoiceWhenDeadEnabled:` → `MiscSettings` + `MiscVoiceWhenDeadController.applyEnabled:` → `Unavailable` (UI hiển thị `VoiceDead: Unavailable`).
- **Kết luận:** **Hiểu đúng logic gốc & an toàn bảo mật, nhưng ở runtime hiện tại chỉ dừng ở `Disabled / Unavailable` (chưa kết nối staging voice bridge hoặc death state thực tế).**

### B. Chức năng 02 — `Voice Chat Khi Bị Câm`

- **Mục đích ban đầu:** Kiểm thử hành vi voice khi bị mute, phân biệt local mic OFF vs peer mute vs server moderation mute.
- **Logic gốc tìm thấy trong game:**
  - `BlockVoiceMuteController` (`Type[152]`): `_isManuallyMuted`, `_sfuMutes`, `ApplyMute`, `MuteOnSfuAsync`, `CurrentSfuMute`, `IsManuallyMutedInGameWorld`.
  - `Wwv.Voice.IWwvVoice` (`Type[22620]`): `SetMuted`, `MutePeerAsync`, `UnmutePeerAsync`.
  - `Wwv.Voice.WwvVoiceErrorReason` (`Type[22645]`): `MicDenied`, `CannotMuteSelf`, `NotInRoom`, `RateLimited`, `ServerError`.
- **Logic implementation hiện tại (`MiscVoiceWhenMutedController.m`):**
  - `applyEnabled:NO` → `Disabled (Local & SFU mutes enforced)`.
  - `applyEnabled:YES` → `Unavailable (Moderation/SFU mute cannot be bypassed)`.
  - **Không** đọc trạng thái `BlockVoiceMuteController` thực tế trong game và **không** vượt qua mute.
- **Sơ đồ luồng:**
  `MiscSectionView (voiceMutedSwitch)` → `handleVoiceMutedChanged:` → `MiscManager.setVoiceWhenMutedEnabled:` → `MiscSettings` + `MiscVoiceWhenMutedController.applyEnabled:` → `Unavailable`.
- **Kết luận:** **Không nhầm lẫn giữa local mute và moderation mute, bảo toàn cơ chế bảo vệ, nhưng mới là state + guard (`BLOCKED` vì thiếu staging voice bridge).**

### C. Chức năng 03 — `IdxTo` (`seatIdxTo`)

- **Mục đích & Ý nghĩa thực tế (xác minh từ metadata):**
  - `Type[4145] .<>c__DisplayClass169_0`: field `seatIdxTo`.
  - `Type[4157] .<OnShowItemThrowAsync>d__171`: fields `seatIdxTo`, `idItemThrow`.
  - `Type[4161] .<SantaClausGiftAsync>d__169`: field `seatIdxTo`.
  - `Type[5946] PlayerPublic`: field `SeatIndex`.
  - → **`IdxTo` = `seatIdxTo`**, là chỉ số ghế đích (`NSInteger`) khi gửi `SendThrowItem` / `OnShowItemThrowAsync`.
- **Logic implementation hiện tại (`MiscIdxToController.m`):**
  - Kiểu `NSInteger`, mặc định `1`, clamp chặt `1..16`, lưu vào `MiscSettings` (`com.heallios.adscontrol.misc.idxTo`).
  - Được `MiscManager` truyền vào `MiscThrowItemController.applyEnabled:targetSeatIdx:`.
- **Sơ đồ luồng:**
  `MiscSectionView (idxToSlider)` → `handleIdxToChanged:` → `MiscManager.setIdxToSeatIndex:` → `MiscIdxToController.updateSeatIdxTo:` → `MiscSettings` (lưu) & label `IdxTo (seatIdxTo): N`.
- **Lỗi nhỏ phát hiện:** Khi kéo `idxToSlider` trong lúc `spamThrowEnabled == YES`, `MiscThrowItemController.detail` không tự cập nhật chuỗi `seatIdxTo=...` cho tới lần toggle tiếp theo (tác động thấp vì `spamThrow` luôn `Unavailable`).
- **Kết luận:** **Hiểu đúng 100% ý nghĩa `seatIdxTo`, có controller & persistence thật, nhưng ở runtime hiện chưa có consumer thực thi gói tin `SendThrowItem` (`BLOCKED`).**

### D. Chức năng 04 — `Spam Throw Item`

- **Mục đích ban đầu:** Kiểm thử có kiểm soát thao tác ném vật phẩm trong staging session được cấp quyền.
- **Logic gốc tìm thấy trong game:**
  - `ItemThrow` (`Type[5434]`): `item_id`, `quantity`, `owned`, `itemInstanceID`.
  - `ThrowItemsModel` (`Type[5444]`): `listThrowItems`, `GetThrowItemsList`.
  - `InGameEventManager` (`Type[4325]`): `OnPlayerWantToThrowItem`.
  - `RealTimeManagerPortal` (`Type[4023]`): `SendThrowItem`, `ResponseThrowStuff`, `OnReceivedThrowItemPacket`.
- **Logic implementation hiện tại (`MiscThrowItemController.m`):**
  - **Không có timer/vòng lặp gửi request** (an toàn tuyệt đối, không spam production).
  - `applyEnabled:NO` → `Disabled (Stopped)`.
  - `applyEnabled:YES` → `Unavailable (No staging throw API; seatIdxTo=N)`.
  - `stopForReason:` được gọi khi bấm `Clear` ở `HiddenRolesSectionView`.
- **Lỗi nhỏ phát hiện:** `stopForReason:` hiện mới được nối khi user bấm nút `Clear` (`onSessionCleared`), chưa tự động gọi khi `HiddenRolesManager` nhận trạng thái `HiddenRoleMatchStateEnd`.
- **Kết luận:** **Không phải checkbox spam mù; có guard và lifecycle stop, nhưng chưa có logic gọi staging throw API / đọc `ItemThrow.owned` (`BLOCKED`).**

---

## 3. Truy vết Callback & Runtime (Section 7)

| Chức năng | UI callback | Controller | Manager/Service | Runtime consumer | Phân loại |
|---|---|---|---|---|---|
| **Voice khi chết** | `MiscSectionView.handleVoiceDeadChanged:` | `MiscVoiceWhenDeadController` | `MiscManager` + `MiscSettings` | **Không có** (chưa nối SFU/staging bridge) | **INTEGRATED_NOT_RUNTIME_VERIFIED / BLOCKED** |
| **Voice khi bị câm** | `MiscSectionView.handleVoiceMutedChanged:` | `MiscVoiceWhenMutedController` | `MiscManager` + `MiscSettings` | **Không có** (chưa nối `BlockVoiceMuteController`/staging) | **INTEGRATED_NOT_RUNTIME_VERIFIED / BLOCKED** |
| **IdxTo** | `MiscSectionView.handleIdxToChanged:` | `MiscIdxToController` | `MiscManager` + `MiscSettings` | Truyền vào `MiscThrowItemController` (chưa có staging sender) | **PARTIALLY_IMPLEMENTED / BLOCKED** |
| **Spam Throw Item** | `MiscSectionView.handleSpamThrowChanged:` | `MiscThrowItemController` | `MiscManager` + `MiscSettings` | **Không có** (chưa có staging throw API) | **INTEGRATED_NOT_RUNTIME_VERIFIED / BLOCKED** |

---

## 4. Kết quả Kiểm thử & Tác động phụ

- **Memory / Retain cycle / Thread / Regression:** Không phát hiện retain cycle (`__weak` ở mọi block), không có timer rò rỉ, không ảnh hưởng Ads, HiddenRoles, Launcher, Dark/Light Theme.
- **Static Audit:** `python Tests/static_audit.py` → `STATIC_AUDIT files=56 checks=241 errors=0` (**PASS**).
- **Unit Tests:** `python Tests/test_adscontrol_logic.py` → `Ran 25 tests in 0.002s OK` (**PASS**).
- **ARM64 Build:** Run `48116132567` (`4fcd09a`) → `status=completed`, `conclusion=success`, artifact `AdsControl-iOS-ARM64-Theos` (`255,174` bytes) (**PASS**).
- **iPhone Runtime:** **NOT TESTED** (`DEVICE TEST NOT PERFORMED`).

---

## 5. Bảng Kết luận Cuối (Section 11)

| Chức năng | Hiểu đúng logic gốc | Code đúng | Runtime tích hợp | Kiểm thử thực tế |
|---|---|---|---|---|
| **Voice Chat Khi Chết** | Có (`UpdateHellChannelPatch` / `_isDead`) | Có khung state + guard | Chưa nối staging voice bridge (`BLOCKED`) | `NOT TESTED` trên iPhone; `PASS` unit guard |
| **Voice Chat Khi Bị Câm** | Có (`BlockVoiceMuteController` vs `MutedUplink`) | Có khung state + guard | Chưa nối staging voice bridge (`BLOCKED`) | `NOT TESTED` trên iPhone; `PASS` unit guard |
| **`IdxTo`** | Có (`seatIdxTo` trong `OnShowItemThrowAsync`) | Có clamp `1..16` + lưu `MiscSettings` | Chưa có throw sender tiêu thụ (`BLOCKED`) | `NOT TESTED` trên iPhone; `PASS` unit clamping |
| **Spam Throw Item** | Có (`ItemThrow` / `SendThrowItem`) | Có guard + `stopForReason:` | Chưa có staging throw API (`BLOCKED`) | `NOT TESTED` trên iPhone; `PASS` unit stop guard |

### Trả lời trực tiếp 6 câu hỏi bắt buộc:
1. **Chức năng nào đã làm đúng?** Kiến trúc module, `IdxTo` (`seatIdxTo`) clamping/persistence, và các cơ chế bảo vệ không vượt quyền/không spam production đều đã làm đúng.
2. **Chức năng nào chỉ có UI?** Không có chức năng nào "chỉ có UI giả" — cả 4 đều có Controller + Settings + Logger riêng, nhưng tầng thực thi vào game đang trả `Unavailable`.
3. **Chức năng nào đang hoạt động sai mục đích?** Không có; không chức năng nào giả mạo thành công hoặc phá hoại production.
4. **Chức năng nào chưa có logic thực tế?** Cả 3 chức năng hành động (`Voice Chat Khi Chết`, `Voice Chat Khi Bị Câm`, `Spam Throw Item`) chưa có tầng giao tiếp runtime với game/staging server, nên luôn dừng ở `Disabled` hoặc `Unavailable`.
5. **Chức năng nào cần thêm dữ liệu hoặc môi trường kiểm thử?** Cả 4 chức năng đều cần **môi trường staging / private test bridge từ Wolvesville** để kiểm thử hợp lệ.
6. **Cần sửa chính xác file và method nào?**
   - `MiscManager.m` (`setIdxToSeatIndex:`): cập nhật lại `throwItemController.detail` khi `spamThrowEnabled == YES`.
   - `HiddenRolesManager.m` / `HiddenRolesSectionView.m` / `AdsControlPanel.m`: tự động gọi `miscManager.stopActiveTestsForReason:@"Match Ended"` khi nhận `HiddenRoleMatchStateEnd` (không chỉ khi bấm `Clear`).
   - Khi có staging bridge từ Wolvesville: bổ sung staging adapter vào `MiscVoiceWhenDeadController.m`, `MiscVoiceWhenMutedController.m`, `MiscThrowItemController.m`.
