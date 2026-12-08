# MISC FEATURES — RESEARCH, LOGIC AUDIT & IMPLEMENTATION
**Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST`  
**Metadata Source:** `Payload/LngSi.app/Data/Managed/Metadata/global-metadata.dat` (`magic=0xfab11baf`, `version=31`)  
**Integrated Module:** `Source/MiscTestController.h/.m` + `MISC` card inside `TEST` tab (`AdsControlPanel.m`)

---

## 1. Phân tích 4 chức năng MISC từ `global-metadata.dat`

### MISC 01 — Voice Chat Khi Chết
1. **Ý nghĩa thực tế:** Điều chỉnh/kiểm thử hành vi kênh thoại khi người chơi chuyển sang trạng thái chết (`_isDead == true`). Trong game gốc, khi chết người chơi bị chuyển sang kênh Ma/Hell (`UpdateHellChannelPatch`) và tách khỏi kênh thoại công khai của người sống.
2. **Class liên quan:** `RealTimeManagerPortal` (`Type[4023]`), `GameMiscController` (`Type[4165]`), `InGameEventManager` (`Type[4325]`), `Wwv.Voice.Internal.WwvVoiceClient` (`Type[23043]`), `Wwv.Voice.Internal.SfuVoiceClient` (`Type[22925]`), `Wwv.Voice.IWwvVoice` (`Type[22620]`).
3. **Method liên quan:** `UpdateHellChannelPatch`, `CheckShowMic`, `ShowFxMeDead`, `ShowFxJoinMicMine`, `SetMuted`, `SetPwfTalk`.
4. **Field liên quan:** `_goFxMeDead`, `_goJoinMicMine`, `WwvVoiceConfig.AuthToken`, `WwvVoiceConfig.DefaultRoom`, `WwvVoiceConfig.MutedUplink`.
5. **Luồng hoạt động:** Server phát tín hiệu chết → `RealTimeManagerPortal.UpdateHellChannelPatch` chuyển kênh SFU/Janus → `WwvVoiceClient` đổi phòng thoại theo token server cấp.
6. **Điều kiện hoạt động / Không hoạt động:** Phụ thuộc hoàn toàn quyền kênh SFU từ server; trong `MiscTestController`, bật ON khi chưa có staging voice bridge sẽ báo `Unavailable` (không vượt quyền SFU).
7. **Khả năng tích hợp:** Đã tích hợp công tắc ON/OFF + trạng thái `Disabled / Unavailable / Enabled / Error` + log `[MISC]` + lưu `NSUserDefaults`.

### MISC 02 — Voice Chat Khi Bị Câm
1. **Ý nghĩa thực tế:** Phân biệt giữa tự tắt mic cục bộ (`SetMuted` / `MicDenied`), bị người chơi khác mute qua SFU (`BlockVoiceMuteController.MuteOnSfuAsync`), và bị server/moderation khóa uplink (`MutedUplink` / `WwvVoiceErrorReason`).
2. **Class liên quan:** `BlockVoiceMuteController` (`Type[152]`), `Wwv.Voice.IWwvVoice` (`Type[22620]`), `Wwv.Voice.WwvVoiceConfig` (`Type[22644]`), `Wwv.Voice.WwvVoiceErrorReason` (`Type[22645]`).
3. **Method liên quan:** `ApplyMute`, `TryStartSfuMute`, `MuteOnSfuAsync`, `CurrentSfuMute`, `IsManuallyMutedInGameWorld`, `RefreshSeatMuteIcon`, `SetMuted`, `MutePeerAsync`, `UnmutePeerAsync`.
4. **Field liên quan:** `_voiceManager`, `_blockManager`, `_seatIds`, `_isManuallyMuted`, `_sfuMutes`, `InitiallyMuted`, `MutedUplink`.
5. **Điều kiện hoạt động / Không hoạt động:** Không cho phép vô hiệu hóa mute của người chơi khác hoặc moderation mute; bật ON khi chưa có staging bridge trả về `Unavailable (Moderation/SFU mute cannot be bypassed)`.
6. **Khả năng tích hợp:** Đã tích hợp công tắc ON/OFF + trạng thái + log `[MISC]` + lưu `NSUserDefaults`.

### MISC 03 — `IdxTo` (`seatIdxTo`)
1. **Ý nghĩa thực tế (đã xác minh từ metadata):** **`IdxTo` là viết tắt của `seatIdxTo`** — chỉ số ghế (`SeatIndex`) của người chơi đích nhận hành động Throw Item / Gift trong phòng đấu.
2. **Class liên quan:** `<>c__DisplayClass169_0` (`Type[4145]`), `<OnShowItemThrowAsync>d__171` (`Type[4157]`), `<SantaClausGiftAsync>d__169` (`Type[4161]`), `GameMiscController` (`Type[4165]`), `ServerGamePlay.Hubs.Game.Model.Transfer.PlayerPublic` (`Type[5946]`).
3. **Method liên quan:** `OnThrowWeaponSignal`, `OnShowItemThrow`, `OnShowItemThrowAsync`, `SantaClausGiftAsync`, `SendThrowItem`.
4. **Field liên quan:** `seatIdxTo`, `idItemThrow`, `SeatIndex`, `RealTimeManagerPortal.nbPlayers`.
5. **Phạm vi & Kiểu dữ liệu:** Số nguyên (`NSInteger`), mặc định `1`, giới hạn an toàn `1..16` (phù hợp số ghế tối đa của phòng Wolvesville). Slider làm tròn số nguyên, chặn giá trị ngoài khoảng `1..16` và lưu `NSUserDefaults`.

### MISC 04 — Spam Throw Item
1. **Ý nghĩa thực tế:** Kiểm thử có kiểm soát thao tác gửi sự kiện ném vật phẩm (`THROW_ITEM` / `SendThrowItem`) tới `seatIdxTo`.
2. **Class liên quan:** `ItemThrow` (`Type[5434]`), `ThrowItemsModel` (`Type[5444]`), `PlayerController` (`Type[2741]`), `InGameEventManager` (`Type[4325]`), `RealTimeManagerPortal` (`Type[4023]`), `EventName` (`Type[1658]`).
3. **Method liên quan:** `GetThrowItemsList`, `ThrowItemClicked`, `ShowHintItemThrow`, `OnPlayerWantToThrowItem`, `SendThrowItem`, `ResponseThrowStuff`, `OnReceivedThrowItemPacket`.
4. **Field liên quan:** `item_id`, `tem_name`, `quantity`, `owned`, `itemInstanceID`, `listThrowItems`, `THROW_ITEM`.
5. **Giới hạn & Bảo vệ:** Server kiểm tra `owned` và `quantity` khi `SendThrowItem` chạy. `MiscTestController` không gửi vòng lặp lên production, trả `Unavailable (No staging throw API)` nếu chưa có staging endpoint, và tự động gọi `stopActiveTestsForReason:` khi nhấn `Clear` / kết thúc phiên.

---

## 2. Bảng kiểm thử MISC (`MISC-01` .. `MISC-08`)

| ID | Chức năng | Kết quả | Bằng chứng |
|---|---|---|---|
| **MISC-01** | Voice Chat Khi Chết | **PASS (Unit)** / **BLOCKED (Staging)** | `test_misc_voice_dead_and_muted_safeguards`; không vượt SFU `UpdateHellChannelPatch`. |
| **MISC-02** | Voice Chat Khi Bị Câm | **PASS (Unit)** / **BLOCKED (Staging)** | `test_misc_voice_dead_and_muted_safeguards`; bảo toàn `BlockVoiceMuteController`. |
| **MISC-03** | `IdxTo` (`seatIdxTo`) | **PASS (Unit)** | `test_misc_idxto_clamping_and_spam_throw_stop_on_session_end` (`1..16`, `seatIdxTo` xác minh từ `Type[4145]/[4157]/[4161]`). |
| **MISC-04** | Spam Throw Item | **PASS (Unit)** / **BLOCKED (Staging)** | `test_misc_idxto_clamping_and_spam_throw_stop_on_session_end`; dừng ngay khi reset session, không gửi request production. |
| **MISC-05** | UI (ON/OFF + Slider) | **PASS (Source/Build)** / **NOT TESTED (iPhone)** | `AdsControlPanel.m` (`miscCard` trong tab `TEST`, Black/White theme, không emoji). |
| **MISC-06** | Settings Persistence | **PASS (Unit)** / **NOT TESTED (iPhone)** | `AdsFloatingPositionStore.m` lưu 4 key `com.heallios.adscontrol.misc.*` vào `NSUserDefaults`. |
| **MISC-07** | Lifecycle | **PASS (Unit)** | `onTestClearTapped` gọi `stopActiveTestsForReason:@"Session Cleared"` và tắt `miscSpamThrow`. |
| **MISC-08** | Regression | **PASS (Unit + Static)** | `STATIC_AUDIT files=40 checks=174 errors=0`; `Ran 25 tests in 0.001s OK`. |

---

## 3. File đã sửa & Giới hạn còn tồn tại

- **File mới:** `Source/MiscTestController.h`, `Source/MiscTestController.m`, `Reports/MISC_FEATURES_ANALYSIS_AND_IMPLEMENTATION.md`.
- **File cập nhật:** `Source/AdsFloatingPositionStore.h/.m`, `Source/AdsControlPanel.h/.m`, `Source/AdsControlLifecycle.m`, `Makefile`, `Build/build_manifest.json`, `Build/build_adscontrol.sh`, `Tests/test_adscontrol_logic.py`.
- **Giới hạn còn tồn tại:** Chưa có staging environment / voice test bridge / throw test endpoint từ Wolvesville và chưa kiểm thử runtime trên iPhone vật lý (`DEVICE TEST NOT PERFORMED`).
