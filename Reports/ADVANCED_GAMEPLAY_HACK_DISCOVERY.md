# ADVANCED GAMEPLAY HACK DISCOVERY — WOLVESVILLE TOOLKIT

- **Mode:** `DISCOVERY_ONLY_NO_IMPLEMENTATION` (Không sửa source, không build, không commit/push)
- **Baseline:** `main` (`878deaafae7cf126e85ab95dd03e7dba92f7b484`)
- **Target IPA:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `UnityFramework` `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, Metadata v31)

---

## 1. Executive Summary

Sau khi loại bỏ hoàn toàn các tiện ích chỉ đọc/thống kê (đồng hồ, bảng sống/chết, tìm kiếm chat, theme, inventory viewer), quá trình kiểm toán sâu `RealTimeManagerPortal`, `InGameEventManager`, `InGameDataAdmin` và `PlayerController` trong `5.40.1196` đã phát hiện **6 cơ chế can thiệp/tự động hóa gameplay thực thụ (`WF-008` đến `WF-013`)** đều dựa trên các method RPC và callback hợp lệ mà client đang sở hữu.

---

## 2. Existing Toolkit Capability Audit

- `Il2CppRuntimeBridge`: Đã có `runOnMainThreadSync:`, `il2cpp_runtime_invoke`, `isUnityObjectAlive:`, `findActiveUnityObjectOfClass:`, `readInt32Field:`, `readObjectField:`, `writeInt32Field:`, `ToolkitDebugManager` trace 11 bước.
- `Multi-Channel Chat`, `Show All Player Roles`, `Spam Throw Item`: Đã sửa các lỗi gốc về code/mapping/fallback (`rawToggleStateForChannel:`, `RoleCode 2..51`, `ThrowItemsModel.listThrowItems`), hiện đang ở trạng thái `ARM64_BUILD_PASS` / chờ kiểm chứng trên iPhone thật (`DEVICE_RUNTIME_PASS = UNVERIFIED`).

---

## 3. Game Gameplay Architecture (`5.40.1196`)

Mọi hành động gameplay trong trận của Wolvesville đi qua hai trục chính:
1. **Outgoing Client Actions:** `RealTimeManagerPortal` (`SendVillagerVoteRequest`, `SendWerewolfVoteRequest`, `CastAbilityRequest`, `SendPassBlasterBombRequest`, `SendThrowItem`, `SendEmoticon`, `SendSeatScopedAction`) và `InGameEventManager` (`SendActivityPing`).
2. **Incoming Server Responses & State:** `RealTimeManagerPortal.ResponseAbility*` (`ResponseAbilitySeerTrueSign`, `ResponseAbilityAuraSeerTrueSense`, `ResponseAbilityDetective`, `ResponseAbilityInspector`, `ResponseAbilityBeastTamer`, `ResponseAbilityWerewolfLinkedReveal`), `InGameEventManager.OnCastRejected`, và các field trạng thái trực tiếp trên `InGameDataAdmin` (`TypeDefIndex: 4293`).

---

## 4–9. System Findings Summary

- **Gameplay Action System:** Client có sẵn các hàm RPC rõ ràng cho vote (`SendVillagerVoteRequest` `0x557E5FC`, `SendWerewolfVoteRequest` `0x557E748`), cast skill (`CastAbilityRequest` `0x557E414`), chuyền bom (`SendPassBlasterBombRequest` `0x557E64C`), ném item (`SendThrowItem` `0x557EA50`) và emote (`SendEmoticon` `0x557E85C`).
- **Ability & Skill System:** `InGameDataAdmin` lưu `abilityDay` (`0x88`), `abilityNight` (`0x8C`), `abilityNightSecond` (`0x90`), `castedAbility` (`0x94`), `persistentTargetSeat` (`0x98`), và `InGameEventManager.OnCastRejected` (`0x55FCA18`) báo lý do server từ chối.
- **Item & Equipment System:** `ThrowItemsModel.listThrowItems` (`0x20`) + `InGameDataAdmin.itemThrow` (`0x118`) cho phép tự chọn item sở hữu; có thể kết hợp `SendEmoticon` + `SendThrowItem` thành chuỗi phản xạ có cooldown.
- **Player Interaction & Event System:** Các callback `ResponseAbilitySeerTrueSign` (`0x557AE80`), `ResponseAbilityAuraSeerTrueSense` (`0x557AFE0`), `ResponseAbilityDetective` (`0x557B058`), `ResponseAbilityInspector` (`0x557B0D4`), `ResponseAbilityBeastTamer` (`0x557B150`) trả kết quả điều tra hợp lệ về client; tuy nhiên trong game gốc một số thông báo chỉ hiện thoáng qua hoặc trong log chat.
- **Client-side Customization:** Ghim kết quả điều tra hợp lệ lên card người chơi (tách riêng với role ẩn của server), giữ nhịp hoạt động hợp lệ (`SendActivityPing` `0x55E72B8`).

---

## 10–12. New Gameplay Feature Proposals, Technical Evidence & Feasibility

### WF-008 — Pre-Armed Vote & Last-Second Vote Guard
- **Nhóm:** `GAMEPLAY AUTOMATION`
- **Cách hoạt động:** Người chơi chọn trước ghế mục tiêu (`Seat 1..16`) trong Toolkit. Khi vào pha `Voting (6)` hoặc `Night (3)` (nếu là Sói), người chơi có thể bấm **Vote Ngay** hoặc bật chế độ **Auto-Vote cuối pha** (tự gửi `SendVillagerVoteRequest(seatIdx)` khi `gameStageRemainTime <= threshold`, mặc định `2.5s`, và `nbSeatVoteChoose == 0`, `!get_isDead`).
- **Tác dụng trực tiếp:** Giảm thao tác chạm card nhỏ trên màn hình, tránh bị lỡ vote hoặc lộ ý đồ vote quá sớm trong pha biểu quyết.
- **Điều kiện hoạt động:** `InGameDataAdmin` active, `!isQuitting`, `!playerControllerMine.get_isDead`, `targetSeat` còn sống trong `lsPlayerController[]`, `gameStage == Voting(6)` (hoặc `Night(3)` cho `SendWerewolfVoteRequest`).
- **Bằng chứng kỹ thuật (VERIFIED_BINARY):**
  - `RealTimeManagerPortal.SendVillagerVoteRequest(int32_t seatIdx)` @ `0x557E5FC` (`A9BE4FF4 A9017BFD 910043FD AA0103F3`)
  - `RealTimeManagerPortal.SendWerewolfVoteRequest(int32_t seatIdx)` @ `0x557E748` (`A9BE4FF4 A9017BFD 910043FD AA0103F3`)
  - `InGameDataAdmin`: `gameStage` (`0x78`), `gameStageRemainTime` (`0x7C`), `nbSeatVoteChoose` (`0x9C`)
- **Kiểm thử:** Unit/integration test kiểm tra điều kiện pha, ngưỡng thời gian, kiểm tra mục tiêu sống/chết và 1 lần gửi duy nhất mỗi pha; test thực tế trên iPhone.
- **Rủi ro & Giới hạn:** `LOW` runtime risk (gọi đúng 1 RPC game có sẵn trên main thread); server vẫn kiểm tra quyền sống/chết và pha hợp lệ.
- **Đánh giá:** `FEASIBLE` | Impact: `HIGH` | Complexity: `LOW` | Compatibility: `VERIFIED`

### WF-009 — Pre-Armed Night/Day Ability Auto-Caster
- **Nhóm:** `GAMEPLAY AUTOMATION`
- **Cách hoạt động:** Cho phép người chơi chọn trước mục tiêu (`seatIdx1`, `seatIdx2` nếu có) trước khi pha Đêm/Ngày bắt đầu. Ngay khi `gameStage` chuyển sang pha hợp lệ, `abilityNight` (`0x8C`) hoặc `abilityDay` (`0x88`) khác `0`, `castedAbility == 0` và `!get_isDead`, module tự gọi `RealTimeManagerPortal.CastAbilityRequest(abilityCode, seatIdx1, seatIdx2, 0, 0)` một lần duy nhất và theo dõi `OnCastRejected` (`0x55FCA18`) để dừng nếu bị từ chối.
- **Tác dụng trực tiếp:** Thực hiện kỹ năng (Soi của Tiên Tri, Bảo Vệ, Cứu/Độc Phù Thủy, Bắn...) ngay khoảnh khắc đầu pha, tránh thao tác chậm dẫn đến mất lượt khi pha ngắn.
- **Điều kiện hoạt động:** Cần xác minh trên thiết bị thật các `abilityCode` đặc biệt cần `targetGangCode`/`targetRoleCode` (ví dụ HeadHunter/Clone/IdentityRobber) vs kỹ năng 1–2 ghế thông thường.
- **Bằng chứng kỹ thuật (VERIFIED_BINARY + SUY LUẬN MỘT PHẦN):**
  - `RealTimeManagerPortal.CastAbilityRequest(int32_t, int32_t, int32_t, int32_t, int32_t)` @ `0x557E414` (`A9BB67FA A9015FF8 A90257F6 A9034FF4`)
  - `InGameEventManager.OnCastRejected` @ `0x55FCA18` (`A9BD57F6 A9014FF4 A9027BFD 910083FD`)
  - `InGameDataAdmin`: `abilityDay` (`0x88`), `abilityNight` (`0x8C`), `abilityNightSecond` (`0x90`), `castedAbility` (`0x94`)
- **Rủi ro & Giới hạn:** `MEDIUM` runtime risk nếu `abilityCode` yêu cầu tham số phụ (`targetGangCode`/`targetRoleCode`) chưa được điền.
- **Đánh giá:** `FEASIBLE_WITH_CONDITIONS` | Impact: `HIGH` | Complexity: `MEDIUM` | Compatibility: `VERIFIED`

### WF-010 — Blaster Bomb Auto-Pass Reflex
- **Nhóm:** `GAMEPLAY AUTOMATION`
- **Cách hoạt động:** Theo dõi `InGameDataAdmin.blasterBombHolderIndex` (`0xE8`). Ngay khi `blasterBombHolderIndex == playerControllerMine.SeatIndex` và `!get_isDead`, tự động gọi `RealTimeManagerPortal.SendPassBlasterBombRequest(targetSeatIdx)` tới ghế còn sống được cấu hình (hoặc ghế ngẫu nhiên còn sống khác bản thân) trong giới hạn `blasterBombRemainingTurn`.
- **Tác dụng trực tiếp:** Phản xạ chuyền bom Blaster gần như tức thì, tránh quên chuyền bom hoặc thao tác trượt dẫn đến nổ chết.
- **Điều kiện hoạt động:** Trận đấu có Blaster, bom đang ở ghế local player, target seat còn sống và hợp lệ.
- **Bằng chứng kỹ thuật (VERIFIED_BINARY):**
  - `RealTimeManagerPortal.SendPassBlasterBombRequest(int32_t targetSeatIdx)` @ `0x557E64C` (`A9BE4FF4 A9017BFD 910043FD AA0103F3`)
  - `InGameDataAdmin`: `blasterBombHolderIndex` (`0xE8`), `blasterBombRemainingTurn` (`0xE4`), `previousBlasterBombHolderIndex` (`0xEC`)
- **Rủi ro & Giới hạn:** `LOW` runtime risk; cần test thực tế trong chế độ có Blaster để xác nhận pha nào server cho phép chuyền bom.
- **Đánh giá:** `FEASIBLE_WITH_CONDITIONS` | Impact: `HIGH` | Complexity: `LOW` | Compatibility: `VERIFIED`

### WF-011 — Persistent Investigative Result Pinning on Player Cards
- **Nhóm:** `GAMEPLAY INFORMATION ADVANTAGE`
- **Cách hoạt động:** Lắng nghe/đọc các kết quả điều tra mà **chính server hợp lệ gửi về cho client** của Tiên Tri (`ResponseAbilitySeerTrueSign`), Tiên Tri Hào Quang (`ResponseAbilityAuraSeerTrueSense`), Thám Tử (`ResponseAbilityDetective`), Thanh Tra (`ResponseAbilityInspector`), Người Thuần Thú (`ResponseAbilityBeastTamer`), Sói Tiên Tri (`ResponseAbilityWerewolfLinkedReveal`), lưu vào bộ nhớ theo `matchId + seatIdx`, và ghim badge/nhãn kết quả (ví dụ: `Good`, `Evil`, `SameTeam`, `DiffTeam`, hoặc `RoleCode`) trực tiếp lên `PlayerController` card cho đến hết trận (không dùng role giả cho người chưa điều tra).
- **Tác dụng trực tiếp:** Giúp người chơi hệ điều tra không bao giờ quên hoặc phải lật lại hàng trăm dòng chat để nhớ đêm 1–3 đã soi ai, phe nào.
- **Điều kiện hoạt động:** Phải xác minh cấu trúc field bên trong các transfer DTO (`SeerTrueSignData`, `SeerTrueSenseData`, `DetectiveInvestigateData`, `BeastTamerCastData`) hoặc đọc trực tiếp từ `PlayerController.OnSeerResponse(seatIdx, roleCode)` / `OnWerewolfLinkedRevealResponse(seatIdx, roleCode)`.
- **Bằng chứng kỹ thuật (VERIFIED_BINARY):**
  - `RealTimeManagerPortal.ResponseAbilitySeerTrueSign` @ `0x557AE80` (`A9BD57F6 A9014FF4 A9027BFD 910083FD`)
  - `RealTimeManagerPortal.ResponseAbilityAuraSeerTrueSense` @ `0x557AFE0`
  - `RealTimeManagerPortal.ResponseAbilityDetective` @ `0x557B058`, `ResponseAbilityInspector` @ `0x557B0D4`, `ResponseAbilityBeastTamer` @ `0x557B150`
  - `PlayerController.OnSeerResponse(int, RoleCode)` & `OnWerewolfLinkedRevealResponse(int, RoleCode)`
- **Rủi ro & Giới hạn:** `LOW–MEDIUM` (cần hook/sub-listener an toàn, tái sử dụng cơ chế `PlayerCardRoleRenderer` của `Show All Player Roles`).
- **Đánh giá:** `FEASIBLE_WITH_CONDITIONS` | Impact: `HIGH` | Complexity: `MEDIUM` | Compatibility: `VERIFIED`

### WF-012 — Reaction Macro (Emote + Throw Item Cooldown Sequence)
- **Nhóm:** `GAMEPLAY AUTOMATION`
- **Cách hoạt động:** Cho phép gắn 1 nút thao tác nhanh hoặc kịch bản có cooldown (`>= 1.5s`) gửi đồng thời `RealTimeManagerPortal.SendEmoticon(seatIdx, emoticonName, isDead)` và `SendThrowItem(...)` tới mục tiêu đang chọn, tự kiểm tra trạng thái sống/chết (`isDead`) và item sở hữu.
- **Tác dụng trực tiếp:** Tự động hóa tương tác biểu cảm + ném vật phẩm hợp lệ trong trận chỉ với một chạm.
- **Điều kiện hoạt động:** Trong trận, có item sở hữu (hoặc emote hợp lệ), tôn trọng cooldown.
- **Bằng chứng kỹ thuật (VERIFIED_BINARY):**
  - `RealTimeManagerPortal.SendEmoticon(int32_t seatIdx, System_String_o* emoticonName, int32_t isDead)` @ `0x557E85C` (`A9BC5FF8 A90157F6 A9024FF4 A9037BFD`)
  - `RealTimeManagerPortal.SendThrowItem` @ `0x557EA50`
- **Rủi ro & Giới hạn:** `LOW` runtime risk (mở rộng trực tiếp từ `MiscThrowItemController`).
- **Đánh giá:** `FEASIBLE` | Impact: `LOW` | Complexity: `LOW` | Compatibility: `VERIFIED`

### WF-013 — AFK Activity Keepalive & Connection Watchdog
- **Nhóm:** `GAMEPLAY AUTOMATION`
- **Cách hoạt động:** Theo dõi `_realtimeConnectionState` (`0x178`) và `isReconnectingVivox` (`0x120`). Khi ở trong trận và người chơi không thao tác lâu (nguy cơ bị đánh dấu AFK khi đang đọc log/chat), định kỳ gọi `InGameEventManager.SendActivityPing()` (`0x55E72B8`) theo chu kỳ an toàn (ví dụ mỗi `20s`, chỉ khi `stage` hợp lệ và đang kết nối).
- **Tác dụng trực tiếp:** Giảm nguy cơ bị kick AFK oan khi người chơi đang quan sát hoặc gõ chat dài.
- **Điều kiện hoạt động:** `InGameEventManager` active và đang kết nối trận. Cần xác minh trên thiết bị thật xem `SendActivityPing` có nhận đủ điều kiện server không.
- **Bằng chứng kỹ thuật (VERIFIED_BINARY):**
  - `InGameEventManager.SendActivityPing()` @ `0x55E72B8` (`F9408800 B4000060 D2800001 17FE6472`)
  - `InGameDataAdmin._realtimeConnectionState` (`0x178`), `isReconnectingVivox` (`0x120`)
- **Rủi ro & Giới hạn:** `LOW` runtime risk; không thể giữ kết nối nếu mạng đã rớt hoàn toàn.
- **Đánh giá:** `FEASIBLE_WITH_CONDITIONS` | Impact: `MEDIUM` | Complexity: `LOW` | Compatibility: `VERIFIED`

---

## 13. Gameplay Impact Ranking & 14. Risk & Compatibility Matrix

| Rank | ID | Feature | Impact | Feasibility | Complexity | Risk | Compatibility |
|---:|---|---|---|---|---|---|---|
| 1 | `WF-008` | Pre-Armed Vote & Last-Second Vote Guard | `HIGH` | `FEASIBLE` | `LOW` | `LOW` | `VERIFIED` |
| 2 | `WF-011` | Persistent Investigative Result Pinning on Player Cards | `HIGH` | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` | `LOW-MEDIUM` | `VERIFIED` |
| 3 | `WF-009` | Pre-Armed Night/Day Ability Auto-Caster | `HIGH` | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` | `MEDIUM` | `VERIFIED` |
| 4 | `WF-010` | Blaster Bomb Auto-Pass Reflex | `HIGH` | `FEASIBLE_WITH_CONDITIONS` | `LOW` | `LOW` | `VERIFIED` |
| 5 | `WF-013` | AFK Activity Keepalive & Connection Watchdog | `MEDIUM` | `FEASIBLE_WITH_CONDITIONS` | `LOW` | `LOW` | `VERIFIED` |
| 6 | `WF-012` | Reaction Macro (Emote + Throw Item Cooldown Sequence) | `LOW` | `FEASIBLE` | `LOW` | `LOW` | `VERIFIED` |

---

## 15. Recommended Features for User Approval (Relation to Existing 3 Modules)

- **`WF-008` (Pre-Armed Vote & Last-Second Vote Guard):** Khả thi cao nhất, ít rủi ro nhất, tác động trực tiếp vào mọi ván đấu.
- **`WF-011` (Persistent Investigative Result Pinning):** Tái sử dụng trực tiếp `PlayerCardRoleRenderer` của **Show All Player Roles** để ghim dữ liệu điều tra *thực sự do server gửi về cho client* (khác với role ẩn bị server khóa).
- **`WF-009` (Ability Auto-Caster)** & **`WF-010` (Blaster Bomb Auto-Pass):** Tự động hóa thao tác phản xạ thực chiến dựa trên `InGameDataAdmin`.
- **Liên hệ với 3 module hiện tại:** Không sửa 3 module trong nhiệm vụ khảo sát này; riêng `WF-011` chia sẻ hạ tầng card renderer với `Show All Player Roles` và `WF-012` chia sẻ `SendThrowItem` + cooldown với `Spam Throw Item`.

---

## 16. Features Rejected and Reasons

- **Can thiệp/đọc role ẩn của người chơi khác khi chưa soi:** `NOT_FEASIBLE` (dữ liệu nằm hoàn toàn ở server).
- **Bỏ qua cooldown kỹ năng hoặc giả mạo kết quả soi/ném:** `NOT_FEASIBLE` / Server-authoritative (`OnCastRejected` & server state từ chối).
- **Dashboard thống kê, đồng hồ đếm ngược, tìm kiếm chat, theme:** Bị loại khỏi danh sách theo quy tắc mục 5 (chỉ là tiện ích thông thường, không phải gameplay intervention).

---

## 17. Unknowns Requiring Further Investigation

1. Field chi tiết bên trong `SeerTrueSignData`, `SeerTrueSenseData`, `DetectiveInvestigateData` (cho `WF-011`).
2. Các `abilityCode` đặc biệt đòi hỏi `targetGangCode`/`targetRoleCode` trong `CastAbilityRequest` (cho `WF-009`).
3. Khoảng thời gian server mong đợi giữa các lần `SendActivityPing()` (cho `WF-013`).

---

## Bảng Đề Xuất Bắt Buộc (Awaiting User Approval)

| ID | Feature Name | Category | Detailed Description | Gameplay Impact | Feasibility | Complexity |
|---|---|---|---|---|---|---|
| `WF-008` | Pre-Armed Vote & Last-Second Vote Guard | `GAMEPLAY AUTOMATION` | Chọn trước ghế mục tiêu; cho phép vote nhanh hoặc tự động gửi `SendVillagerVoteRequest` / `SendWerewolfVoteRequest` khi `gameStageRemainTime` sát cuối pha | `HIGH` | `FEASIBLE` | `LOW` |
| `WF-009` | Pre-Armed Night/Day Ability Auto-Caster | `GAMEPLAY AUTOMATION` | Đặt trước mục tiêu kỹ năng và tự động gọi `RealTimeManagerPortal.CastAbilityRequest` ngay khi vào pha hợp lệ, tự dừng nếu `OnCastRejected` | `HIGH` | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` |
| `WF-010` | Blaster Bomb Auto-Pass Reflex | `GAMEPLAY AUTOMATION` | Tự động phát hiện `blasterBombHolderIndex == localSeat` và gọi `SendPassBlasterBombRequest` chuyền bom sang ghế mục tiêu còn sống | `HIGH` | `FEASIBLE_WITH_CONDITIONS` | `LOW` |
| `WF-011` | Persistent Investigative Result Pinning | `GAMEPLAY INFORMATION ADVANTAGE` | Lưu lại mọi kết quả soi hợp lệ (`ResponseAbilitySeerTrueSign`, `AuraSeer`, `Detective`, `Inspector`, `BeastTamer`) và ghim trực tiếp lên player card suốt trận | `HIGH` | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` |
| `WF-012` | Reaction Macro (Emote + Throw Item Sequence) | `GAMEPLAY AUTOMATION` | Kích hoạt chuỗi `SendEmoticon` + `SendThrowItem` có kiểm soát cooldown (`>= 1.5s`) và kiểm tra sống/chết | `LOW` | `FEASIBLE` | `LOW` |
| `WF-013` | AFK Activity Keepalive & Connection Watchdog | `GAMEPLAY AUTOMATION` | Giám sát `_realtimeConnectionState` / `isReconnectingVivox` và gửi `InGameEventManager.SendActivityPing()` định kỳ hợp lệ để tránh bị đánh dấu AFK | `MEDIUM` | `FEASIBLE_WITH_CONDITIONS` | `LOW` |
