# BREAKTHROUGH GAMEPLAY CAPABILITY RESEARCH — WOLVESVILLE TOOLKIT

- **Mode:** `RESEARCH_ONLY_NO_IMPLEMENTATION` (Không sửa source, không thêm class/module, không build, không commit/push)
- **Baseline:** `main` (`878deaafae7cf126e85ab95dd03e7dba92f7b484`)
- **Target IPA:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `UnityFramework` `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, Metadata v31)

---

## 1. Tóm tắt Kiến trúc Gameplay & Cơ chế Chưa Khai thác

Kiểm toán sâu `dump/tool_based_il2cpp/dump.cs` và `script.json` cho thấy bên cạnh các module hiện có (`Multi-Channel Chat`, `Show All Player Roles`, `Spam Throw Item`), game sở hữu nhiều nguồn dữ liệu và luồng sự kiện **chưa từng được khai thác** bởi Toolkit:

1. **`InGameDataAdmin.LsHistory` (`0x160`, `List<StageRecord>`) & `StageEvent` (`TypeDefIndex: 3614`):** Lưu toàn bộ lịch sử từng pha (`stage`, `iteration`, `lsStageEvent` với `localizeKey`, `dictLocalizeKeyValue`, `GetSeatIndex()`).
2. **`InGameDataAdmin.listRoleInMatchStatus` (`0x40`, `List<RoleStatusItem>`) & `LsGoodRole` (`0x30`):** Lưu số lượng từng role trong ván và trạng thái chết/sống công khai (`RoleStatusItem`: `isDead`, `roleCode`, `nbQuantity`).
3. **`Ability.Code` (`TypeDefIndex: 5994`, `1..31+`) & `RealTimeManagerPortal.CastAbilityRequest` (`0x557E414`) + `InGameEventManager.OnCastRejected` (`0x55FCA18`):** Toàn bộ trạng thái kỹ năng (`abilityDay` `0x88`, `abilityNight` `0x8C`, `abilityNightSecond` `0x90`, `castedAbility` `0x94`) và phản hồi từ chối của server.
4. **Chuỗi callback điều tra hợp lệ (`ResponseAbilitySeerTrueSign` `0x557AE80`, `ResponseAbilityAuraSeerTrueSense` `0x557AFE0`, `ResponseAbilityDetective` `0x557B058`, `ResponseAbilityInspector` `0x557B0D4`, `ResponseAbilityBeastTamer` `0x557B150`).**
5. **Hệ thống vote & phản xạ đặc biệt (`SendVillagerVoteRequest` `0x557E5FC`, `SendWerewolfVoteRequest` `0x557E748`, `SendPassBlasterBombRequest` `0x557E64C`, `blasterBombHolderIndex` `0xE8`, `seatImprisoned` `0x124`).**

---

## 2. Các Đề xuất Đột phá (Ranked by Impact, Differentiation & Feasibility)

### Rank 1 — `WF-014`: Tactical Scenario & Role-Contradiction Deduction Engine
- **Phân loại:** `BREAKTHROUGH_CANDIDATE` (Gameplay Intelligence Engine + Tactical Scenario Analyzer)
- **Mô tả chi tiết:** Bộ giải ràng buộc logic (Constraint Solver) hợp nhất 4 nguồn dữ liệu công khai/được cấp quyền của client (`listRoleInMatchStatus`, `LsHistory`/`StageEvent`, `MultiChannelChatRepository` `showRole`/`announceDeath`/`announceRevive`, và kết quả `ResponseAbility*` của chính người chơi) để:
  1. Tính chính xác số lượng từng role còn sống chưa lộ trong deck (`total_in_deck - confirmed_dead`).
  2. Tự động phát hiện **mâu thuẫn khai role** (ví dụ: 2 người cùng nhận role chỉ có 1 slot, hoặc nhận role đã chết).
  3. Lan truyền ràng buộc logic từ kết quả Thám Tử / Tiên Tri / Thanh Tra (ví dụ: `Detective` báo Seat A và Seat B khác phe -> khi Seat A chết là Sói, Seat B tự động được nâng độ tin cậy phe Dân/Solo).
  4. Tách bạch tuyệt đối `CONFIRMED_FACT` vs `INFERRED_HYPOTHESIS (confidence %)` — không bao giờ biến suy đoán thành sự thật.
- **Tác dụng trong gameplay:** Biến dữ liệu rời rạc thành **khuyến nghị mục tiêu tối ưu** (ai đáng nghi nhất để vote/bắn/soi, ai đáng tin nhất để bảo vệ).
- **Điểm khác biệt:** Không phải bảng thống kê hay log viewer; đây là **reasoning engine** tạo lợi thế suy luận chiến thuật theo thời gian thực.
- **Class / Method / Field liên quan:** `InGameDataAdmin` (`listRoleInMatchStatus` `0x40`, `LsHistory` `0x160`, `lsSeatDead` `0xB0`), `RoleStatusItem` (`5224`), `StageRecord` (`3609`), `StageEvent` (`3614`: `localizeKey`, `dictLocalizeKeyValue`, `GetSeatIndex` `0x54FA70C`), `RealTimeManagerPortal.ResponseAbility*` (`0x557AE80..0x557B150`).
- **Khả thi / Độ phức tạp / Rủi ro:** `FEASIBLE_WITH_CONDITIONS` | `HIGH` | `LOW–MEDIUM` (cần xác minh cấu trúc `dictLocalizeKeyValue` của `StageEvent` trên runtime thật).
- **Phương pháp xác minh:** Unit test bộ giải ràng buộc trên các kịch bản ván đấu 16 người giả lập (kèm bài test đối chứng phát hiện mâu thuẫn role và lan truyền phe).

---

### Rank 2 — `WF-015`: Adaptive Role-Aware Action & Ability Orchestrator
- **Phân loại:** `BREAKTHROUGH_CANDIDATE` (Adaptive Action Engine + Advanced Ability Assistant)
- **Mô tả chi tiết:** Trợ lý kỹ năng nhận biết ngữ cảnh ván đấu dựa trên `PlayerData.roleCode`, `Ability.Code` (`5994`), `gameStage`, `seatImprisoned`, và kết quả từ `WF-014`:
  1. Tự động lọc bỏ mục tiêu vô hiệu (đã chết, đang bị nhốt nếu kỹ năng không tác dụng, bản thân khi không hợp lệ, ghế đã soi đêm trước).
  2. Xếp hạng mục tiêu hợp lệ theo vai trò hiện tại (Soi -> ưu tiên ghế chưa có thông tin; Bảo vệ -> ưu tiên ghế `CONFIRMED_VILLAGE` có giá trị cao; Súng/Phù Thủy -> ưu tiên ghế `CONTRADICTION_HIGH`).
  3. Khi được người dùng bật chế độ trợ lý/xác nhận, tự động gọi `CastAbilityRequest` (`0x557E414`) đúng thời điểm đầu pha và tự xử lý phản hồi `OnCastRejected` (`0x55FCA18`).
- **Tác dụng trong gameplay:** Giảm sai sót thao tác kỹ năng trong các pha đêm ngắn và đồng bộ hóa việc chọn mục tiêu với dữ liệu suy luận của trận.
- **Điểm khác biệt:** Hiểu ngữ cảnh role + trạng thái mục tiêu + lý do từ chối của server, thay vì gọi RPC mù quáng.
- **Class / Method / Field liên quan:** `InGameDataAdmin` (`abilityDay` `0x88`, `abilityNight` `0x8C`, `abilityNightSecond` `0x90`, `castedAbility` `0x94`, `seatImprisoned` `0x124`), `Ability.Code` (`5994`), `RealTimeManagerPortal.CastAbilityRequest` (`0x557E414`), `InGameEventManager.OnCastRejected` (`0x55FCA18`).
- **Khả thi / Độ phức tạp / Rủi ro:** `FEASIBLE_WITH_CONDITIONS` | `HIGH` | `MEDIUM` (cần test trên iPhone với các role đặc thù có `targetGangCode`/`targetRoleCode`).
- **Phương pháp xác minh:** Test ma trận điều kiện hợp lệ theo từng `Ability.Code` (`2..31`) và giả lập `OnCastRejected`.

---

### Rank 3 — `WF-016`: Rule-Driven Dynamic Event Reaction Engine
- **Phân loại:** `BREAKTHROUGH_CANDIDATE` (Dynamic Event Reaction System)
- **Mô tả chi tiết:** Kiến trúc phản ứng theo sự kiện (Event-Driven Rules Engine) do người dùng tự bật từng quy tắc an toàn (`IF <Event/State> AND <Guard> THEN <Bounded Action>`):
  - Quy tắc chuyền bom: `blasterBombHolderIndex == localSeat` -> gọi `SendPassBlasterBombRequest` (`0x557E64C`) sang ghế nghi ngờ cao nhất còn sống.
  - Quy tắc chốt vote cuối pha: `gameStage == Voting(6)` & `gameStageRemainTime <= 2.5s` & `nbSeatVoteChoose == 0` -> gọi `SendVillagerVoteRequest` (`0x557E5FC`) theo mục tiêu đã khóa.
  - Quy tắc cảnh báo/ghim sự kiện: khi nhận `StageEvent` chết/hồi sinh/lộ role -> cập nhật ngay `WF-014` và highlight card.
- **Tác dụng trong gameplay:** Phản xạ tự động ở cấp mili-giây đối với các sự kiện bất ngờ (nhận bom Blaster, lật kèo cuối giây vote) trong khuôn khổ hợp lệ của game.
- **Điểm khác biệt:** Hợp nhất tất cả phản ứng sự kiện vào một rule engine có guard chống lặp vô hạn và bắt buộc người dùng kích hoạt tường minh.
- **Class / Method / Field liên quan:** `InGameDataAdmin` (`gameStage`, `gameStageRemainTime`, `blasterBombHolderIndex`, `lsSeatDeadInPhase`), `RealTimeManagerPortal` (`SendPassBlasterBombRequest` `0x557E64C`, `SendVillagerVoteRequest` `0x557E5FC`, `SendWerewolfVoteRequest` `0x557E748`).
- **Khả thi / Độ phức tạp / Rủi ro:** `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` | `LOW–MEDIUM` (cần xác nhận từng rule trên trận test).
- **Phương pháp xác minh:** Unit test rule evaluator (cooldown, one-shot guard per phase, disable on match end).

---

### Rank 4 — `WF-017`: Retroactive Vote-Graph & Coalition Anomaly Analyzer
- **Phân loại:** `ADVANCED_GAMEPLAY` (Gameplay Intelligence Engine)
- **Mô tả chi tiết:** Theo dõi biến động phiếu bầu trên các player card (`_txtSeatIndexVoting`, `ShowAmountVillageVoting`, `ShowAmountWereWolfVoting`) qua từng vòng vote. Khi một người chơi chết và lộ là phe Sói/Ác, hệ thống truy ngược lịch sử vote để phát hiện những người chơi liên tục không vote hoặc rút phiếu vào giây cuối để cứu đồng bọn.
- **Tác dụng trong gameplay:** Phát hiện đồng minh ngầm / hành vi bussing của phe Sói ở giai đoạn giữa và cuối trận.
- **Điểm khác biệt:** Phân tích chuỗi hành vi qua nhiều pha thay vì chỉ đếm số vote hiện tại.
- **Class / Method / Field liên quan:** `PlayerController` (`_txtSeatIndexVoting` `0x170`, `ShowAmountVillageVoting` `0x53CD89C`?, `ShowAmountWereWolfVoting`), `InGameDataAdmin.minimumMarkVoteDie` (`0x70`), `StageRecord.iteration` (`0x14`).
- **Khả thi / Độ phức tạp / Rủi ro:** `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` | `LOW` (cần xác minh cơ chế đọc số phiếu từng người vote vs tổng phiếu trên card).
- **Phương pháp xác minh:** Test đồ thị vote trên dữ liệu fixture 3 vòng vote.

---

## 3. So sánh với Ba Module Hiện tại

- `WF-014` tận dụng dữ liệu đầu vào từ `MultiChannelChatRepository` (`InGameLogChatType`) và xuất kết quả ràng buộc lên `PlayerCardRoleRenderer` của `Show All Player Roles` (tách biệt nhãn `INFERRED` khỏi `VERIFIED`).
- `WF-015` và `WF-016` tái sử dụng toàn bộ mô hình an toàn của `Il2CppRuntimeBridge` + `ToolkitDebugManager` (main-thread dispatch, `isUnityObjectAlive:`, `OnCastRejected` guard, one-shot/cooldown guard).

---

## 4. Ý tưởng Bị loại (Theo Mục 1 & Mục 5)

- Countdown, bảng sống/chết, tìm kiếm chat, lọc hệ thống chat, preset cấu hình, theme, inventory viewer đơn thuần: Đã loại bỏ khỏi danh sách đột phá vì chỉ là tiện ích hiển thị/QoL.
- Đọc role ẩn hoặc kênh chat riêng không được server gửi: Bị loại (`NOT_FEASIBLE` / server-authoritative).

---

## 5. Top Đề xuất Đáng Đầu tư Nhất (Chờ Người dùng Duyệt)

| Rank | ID | Feature Name | Category | Gameplay Impact | Feasibility | Complexity |
|---:|---|---|---|---|---|---|
| 1 | `WF-014` | Tactical Scenario & Role-Contradiction Deduction Engine | `BREAKTHROUGH_CANDIDATE` | `HIGH` | `FEASIBLE_WITH_CONDITIONS` | `HIGH` |
| 2 | `WF-015` | Adaptive Role-Aware Action & Ability Orchestrator | `BREAKTHROUGH_CANDIDATE` | `HIGH` | `FEASIBLE_WITH_CONDITIONS` | `HIGH` |
| 3 | `WF-016` | Rule-Driven Dynamic Event Reaction Engine | `BREAKTHROUGH_CANDIDATE` | `HIGH` | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` |
| 4 | `WF-017` | Retroactive Vote-Graph & Coalition Anomaly Analyzer | `ADVANCED_GAMEPLAY` | `MEDIUM–HIGH` | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` |
