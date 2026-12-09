# SECOND-PASS DEEP GAMEPLAY MOD DISCOVERY — WOLVESVILLE TOOLKIT

- **Mode:** `RESEARCH_ONLY_NO_IMPLEMENTATION` (Không sửa source, không thêm hook/module, không build, không commit/push)
- **Baseline:** `main` (`878deaafae7cf126e85ab95dd03e7dba92f7b484`)
- **Target IPA:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `UnityFramework` `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, Metadata v31)
- **Skills Applied:** `systematic-debugging`, `code-review-checklist`, `testing-patterns` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\`)

---

## PART 1 — Existing Feature Exclusion

Toàn bộ các mục sau đã được đưa vào danh sách loại trừ tuyệt đối trước khi đánh giá phát hiện mới:
- **Existing Modules:** `Multi-Channel Chat`, `Show All Player Roles`, `Spam Throw Item`, `Ads Control`, `ToolkitDebugManager`.
- **Previous `WF-001`..`WF-017`:** Countdown/Telemetry (`WF-001`), Role Deck (`WF-002`), Stage History (`WF-003`), Target Inspector (`WF-004`), Throw Selector (`WF-005`), Chat Search/Filter (`WF-006`), Presets (`WF-007`), Auto-Vote (`WF-008`), Ability Auto-Cast (`WF-009`), Auto Pass Bomb (`WF-010`), Investigative Pinning (`WF-011`), Reaction Macro (`WF-012`), AFK Keepalive (`WF-013`), Deduction Solver (`WF-014`), Adaptive Ability Orchestrator (`WF-015`), Event Reaction Engine (`WF-016`), Vote-Graph Analyzer (`WF-017`).
- **Previous `MOD-001`..`MOD-008`:** Original Role Reveal (`MOD-001`), Investigative Pinning (`MOD-002`), Auto Vote (`MOD-003`), Ability Auto-Caster (`MOD-004`), Auto Pass Bomb (`MOD-005`), Teammate Hint Retention (`MOD-006`), Priority Mic Slot Grabber (`MOD-007`), Client Mute Recovery (`MOD-008`).

---

## PART 2 — Architecture Coverage

Khảo sát các hệ thống hoàn toàn chưa được Toolkit chạm tới trong `dump/tool_based_il2cpp/dump.cs` và `script.json`:
1. **Hero Backfill Matchmaking System:** `HeroChooseMatchTypeController`, `HeroFindingMatchController`, `HeroReceiveMatchOfferController` (`TypeDefIndex: 6760`), `RealtimeServerPortal.OnHeroJoining`.
2. **Voice / SFU / Vivox Audio Pipeline:** `GameVoiceController` (`TypeDefIndex: 4258`), `BlockVoiceMuteController` (`TypeDefIndex: 152`), `VoiceServiceManager`, `MuteMicController`.
3. **Realtime Hub Packet Recovery & Reconciliation:** `RealtimeServerPortal` (`StartRecoverPacketProcessAfterReconnected`, `OnReconnectFetchMessage`, `SendRealTimeRequest`, `IsProcessingReconnectPackets`, `ClientOpCode.FetchPacketSentToMe = 16`).
4. **Ability UI Controller (`GameAbilityController` `4131`):** Đã kiểm tra và đối chiếu quy tắc chống trùng lặp (xem Part 4).

---

## PART 3 — Genuinely New Discoveries

### `SP-001` — Hero Match Offer Filter & Instant Backfill Acceptor
- **Intervention Type:** `NEW_GAME_ACTION_CAPABILITY`
- **Gameplay Impact:** Trong chế độ **Hero** (thay thế người chơi thoát giữa trận), lời mời vào trận chỉ tồn tại trong vài giây trước khi tự từ chối (`_txtRemainTimeUntilAutoReject`). Cơ chế mới cho phép lọc theo chế độ chơi mong muốn (`matchGameMode`, `HeroGameModeSetting`) và tự động chấp nhận (`BtnAccept_OnClicked`) hoặc từ chối (`BtnReject_OnClicked`) ngay lập tức để vào đúng ván đấu mong muốn mà không bị hết giờ.
- **Điểm khác biệt so với module cũ:** Hoạt động ở tầng **matchmaking backfill (Hero)** — hoàn toàn khác với in-match chat, role card, throw item, vote hay ability.
- **Class / Method / Field / RVA:**
  - `HeroReceiveMatchOfferController` (`TypeDefIndex: 6760`): `_txtRemainTimeUntilAutoReject` (`0x20`), `_txtReceiveMatchOfferDesc` (`0x28`), `_btnReject` (`0x30`), `_btnAccept` (`0x38`), `_setting` (`0x40`), `OnAcceptMatchOffer` (`0x50`)
  - `SetData(string, HeroGameModeSetting)` @ `0x58E67D8`, `BtnAccept_OnClicked()` @ `0x58E7E78`, `BtnReject_OnClicked()` @ `0x58E7EBC`
- **Data Flow:** `INPUT (Server Hero Offer -> SetData(matchGameMode, setting))` -> `GAME LOGIC (Kiểm tra mode whitelist của user)` -> `VALIDATION (HeroReceiveMatchOfferController active & chưa timeout)` -> `STATE CHANGE (OnAcceptMatchOffer / OnRejectMatchOffer)` -> `OUTPUT (Chuyển vào trận Hero hoặc bỏ qua về hàng chờ)`
- **Validation Boundary:** `SERVER_VALIDATION_REQUIRED` (server quyết định gửi offer và cấp slot trận; client chỉ phản hồi chấp nhận/từ chối offer hợp lệ).
- **Feasibility / Complexity / Risks:** `FEASIBLE_WITH_CONDITIONS` | `LOW–MEDIUM` | Cần test trên tài khoản có mở khóa chế độ Hero để xác nhận chuỗi `matchGameMode`.
- **Test Strategy:** Unit test rule lọc `matchGameMode` + kiểm thử trực tiếp trên hàng chờ Hero.

---

### `SP-002` — Multi-Channel Voice Speech Attribution & PWF Audio Bridge
- **Intervention Type:** `NEW_INTERACTION_CAPABILITY`
- **Gameplay Impact:** `Multi-Channel Chat` hiện chỉ xử lý **tin nhắn văn bản**. `GameVoiceController` (`TypeDefIndex: 4258`) nắm giữ `_dictUserSpeechDetection` (`Dictionary<VoiceChannel.Type, Dictionary<string, bool>>` tại `0x28`), `currentPlayerAudioEnergy` (`0x40`), `IsPlayerSpeakingInMyTransmittingChannel` (`0x55D0FF8`), `SetPwfTalking` (`0x55D2464`), và `BlockVoiceMuteController` (`TypeDefIndex: 152`). Module mới tách biệt việc **phát hiện ai đang truyền âm thanh/nói trong các kênh voice mà client đã tham gia** (`Public`, `Werewolves`, `InJail`, `InBed`, `Hell`, `PWF`) kèm trạng thái mute cục bộ (`IsManuallyMutedInGameWorld` `0x51D3360`) và khôi phục kết nối SFU (`OnVoiceServiceAutoRecoverConnectionSuccess` `0x55D2AD0`).
- **Điểm khác biệt so với module cũ:** Tác động vào **hệ thống Voice / Audio SFU** (`GameVoiceController`), không trùng với text chat (`InGameChatLogController`), không chạm quyền moderation.
- **Class / Method / Field / RVA:**
  - `GameVoiceController` (`4258`): `_transmittingChannel` (`0x20`), `_dictUserSpeechDetection` (`0x28`), `_dictChannel` (`0x38`), `currentPlayerAudioEnergy` (`0x40`), `get_IsSfuVoice` (`0x55CC350`), `IsPlayerSpeakingInMyTransmittingChannel` (`0x55D0FF8`), `SetPwfTalking` (`0x55D2464`), `Mute` (`0x55D1398`)
  - `BlockVoiceMuteController` (`152`): `TryStartSfuMute` (`0x51D2BE0`), `IsManuallyMutedInGameWorld` (`0x51D3360`), `RefreshSeatMuteIcon` (`0x51D21E0`)
- **Data Flow:** `INPUT (SFU/Vivox Voice Callback -> _dictUserSpeechDetection)` -> `GAME LOGIC (Đối chiếu playerId với lsPlayerController)` -> `VALIDATION (Chỉ đọc kênh client đã được cấp quyền tham gia)` -> `STATE CHANGE (Cập nhật trạng thái đang nói / mất kết nối SFU)` -> `OUTPUT (Hiển thị chỉ báo speaking theo kênh / tự khôi phục audio state)`
- **Validation Boundary:** `CLIENT_SIDE_ONLY` (chỉ đọc dữ liệu voice của các kênh server SFU đã nối cho client).
- **Feasibility / Complexity / Risks:** `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` | Phụ thuộc `GameVoiceController` active trong trận có voice; không vượt quyền server mute.
- **Test Strategy:** Kiểm thử đọc `_dictUserSpeechDetection` & `IsSfuVoice` trong trận voice test.

---

### `SP-003` — Realtime Hub Packet Desync Reconciliation (`FetchPacketSentToMe`)
- **Intervention Type:** `NEW_STATE_MODIFICATION_CAPABILITY`
- **Gameplay Impact:** Trên iOS, khi app bị chuyển nền ngắn hoặc đổi mạng Wi-Fi/4G, client có thể bị lệch trạng thái trận do rớt gói SignalR/Hub mà chưa kích hoạt màn hình reconnect. Cơ chế mới giám sát `RealtimeServerPortal.IsHubServiceTerminated`, `IsProcessingReconnectPackets`, và `InGameDataAdmin._realtimeConnectionState`, cho phép kích hoạt `StartRecoverPacketProcessAfterReconnected()` (`0x5261480`) hoặc gửi `ClientOpCode.FetchPacketSentToMe (16)` qua `SendRealTimeRequest` (`0x52614EC`) để đồng bộ lại toàn bộ `PacketSentToPlayer` bị lỡ.
- **Điểm khác biệt so với module cũ:** Khác hoàn toàn với `WF-013` (`SendActivityPing` chống AFK); đây là **cơ chế phục hồi gói tin & đồng bộ lại state client-server** ở tầng `RealtimeServerPortal`.
- **Class / Method / Field / RVA:**
  - `RealtimeServerPortal`: `StartRecoverPacketProcessAfterReconnected()` @ `0x5261480`, `OnReconnectFetchMessage(PacketSentToPlayer)` @ `0x52616D4`, `SendRealTimeRequest` @ `0x52614EC` / `0x52660A8` / `0x52662AC`
  - `ClientOpCode` (`5976`): `FetchPacketSentToMe = 16`
- **Data Flow:** `INPUT (Phát hiện lệch stage / gián đoạn mạng)` -> `GAME LOGIC (Kiểm tra !IsProcessingReconnectPackets)` -> `VALIDATION (Hub đã nối lại, gọi FetchPacketSentToMe=16)` -> `STATE CHANGE (Server trả PacketSentToPlayer -> OnReconnectFetchMessage)` -> `OUTPUT (Client đồng bộ lại state trận mà không cần restart app)`
- **Validation Boundary:** `SERVER_VALIDATION_REQUIRED` (server chỉ phát lại các `PacketSentToPlayer` thuộc về người chơi).
- **Feasibility / Complexity / Risks:** `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` | Cần xác minh tham số `Dictionary<string, object>` hoặc `int` đi kèm `FetchPacketSentToMe (16)` khi gọi `StartRecoverPacketProcessAfterReconnected`.
- **Test Strategy:** Giả lập chuyển nền / ngắt mạng ngắn trong trận test và xác minh `OnReconnectFetchMessage` nhận đủ gói bù.

---

## PART 4 — Duplicate Rejection

Các hướng sau đã bị **loại bỏ** vì vi phạm quy tắc chống trùng lặp (Mục 3D):
- `GameAbilityController._btnCancelTargetAbility` / `_btnSwitchAbility` (`TypeDefIndex: 4131`): Bị loại (`DUPLICATE` / gần với `WF-009` & `MOD-004` Ability Auto-Caster).
- `InGameEventManager.OnSetWerewolfLeaderAbilityHintTarget` / `OnSetBomberPlaceBombAbilityTargetFx`: Bị loại (`DUPLICATE` của `MOD-006`).
- `InGameDataAdmin.gameStageRemainTime` / `LsHistory` / `listRoleInMatchStatus`: Bị loại (`DUPLICATE` của `WF-001`, `WF-002`, `WF-003`, `WF-014`).
- `SendSeatScopedAction` (`0x557E35C`): Chỉ là wrapper điều phối `ClientOpCode` (`3, 4, 5, 7, 11, 12, 18, 19, 20`) — không phải cơ chế mới độc lập.

---

## PART 5 — Technical Limitations

- Toàn bộ `SP-001`, `SP-002`, `SP-003` chỉ can thiệp trong phạm vi dữ liệu và RPC hợp lệ của client; không thể vượt quyền server (không ép nhận slot Hero nếu server đã đóng, không nghe voice kênh server chưa cấp, không lấy gói của người chơi khác).

---

## PART 6 — Final Ranking (Only Genuinely New Discoveries)

| Rank | ID | Feature Name | Classification | Feasibility | Complexity |
|---:|---|---|---|---|---|
| 1 | `SP-003` | Realtime Hub Packet Desync Reconciliation (`FetchPacketSentToMe`) | `NEW_STATE_MODIFICATION_CAPABILITY` | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` |
| 2 | `SP-001` | Hero Match Offer Filter & Instant Backfill Acceptor | `NEW_GAME_ACTION_CAPABILITY` | `FEASIBLE_WITH_CONDITIONS` | `LOW–MEDIUM` |
| 3 | `SP-002` | Multi-Channel Voice Speech Attribution & PWF Audio Bridge | `NEW_INTERACTION_CAPABILITY` | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` |
