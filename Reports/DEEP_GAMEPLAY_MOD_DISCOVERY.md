# DEEP GAMEPLAY MODIFICATION DISCOVERY — WOLVESVILLE TOOLKIT

- **Mode:** `SCAN_RESEARCH_VERIFY_REPORT_ONLY` (Không sửa source, không thêm hook/module, không build, không commit/push)
- **Baseline:** `main` (`878deaafae7cf126e85ab95dd03e7dba92f7b484`)
- **Target IPA:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `UnityFramework` `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, Metadata v31)
- **Skills Applied:** `systematic-debugging`, `code-review-checklist`, `testing-patterns` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\`)

---

## PHẦN I — PROJECT SCAN

### 1. Tổng quan Source đã Quét
- `Source/Il2CppRuntimeBridge.h/.m` (bridge dùng chung, `ensureResolved`, `runOnMainThreadSync:`, `isUnityObjectAlive:`, `il2cpp_runtime_invoke`, GCHandle tracking).
- `Source/MultiChannelChat*`, `Source/HiddenRoles*`, `Source/PlayerCardRoleRenderer.*`, `Source/ShowAllPlayerRolesController.*`, `Source/Misc*`, `Source/Ads*`, `Source/ToolkitDebug*`.

### 2. Hệ thống Gameplay & Cơ chế Chưa Khai thác trong `5.40.1196`
- **Ability & Target System:** `PlayerController.InvokeAbility` (`0x53C95AC`), `get_IsLocalAbilityDisabled` (`0x53C557C`), `OnShowTargetAbility` (`0x53C64B4`), `RealTimeManagerPortal.CastAbilityRequest` (`0x557E414`), `InGameEventManager.OnCastRejected` (`0x55FCA18`).
- **Role & Original-Role Disclosure:** `PlayerController.ShowRevealRoleOriginalUI` (`0x53CD014`), `PlayerData.roleCodeOriginal` (`0x40`), `InGameEventManager.OnUpdateWerewolfChannel` (`0x55FA9B8`), `OnUpdateReaperChannel` (`0x55FAB0C`), `OnUpdatePlayerChannelPrivate` (`0x55FA910`).
- **Teammate Target Hints:** `InGameDataAdmin.LsWereWolfLeaderTarget` (`0x150`), `LsBomberPlaceBombTarget` (`0xD8`), `LsKillerStabTarget` (`0xF8`), `InGameEventManager.OnHideAllTargetResponse` (`0x55FB770`), `OnHideHindAllAbilityOtherPlayer` (`0x55F9B2C`).
- **Vote, Bomb & Mic Systems:** `SendVillagerVoteRequest` (`0x557E5FC`), `SendWerewolfVoteRequest` (`0x557E748`), `SendPassBlasterBombRequest` (`0x557E64C`), `SendClientJoinMicRequest` (`0x557E798`), `InGameDataAdmin.lsMicSeat` (`0xC0`), `InGameEventManager.OnMicStatusChanged` (`0x55FC8C0`).
- **Generic Action & Ping:** `RealTimeManagerPortal.SendSeatScopedAction` (`0x557E35C` / `0x557E3B8`), `SendSuicidalRequest` (`0x557E69C`), `InGameEventManager.SendActivityPing` (`0x55E72B8`).

---

## PHẦN II — NEW MOD CANDIDATES

### `MOD-001` — Original-Role Reveal on Converted/Cloned Players
- **Nhóm can thiệp:** `INFORMATION_DISCLOSURE`
- **Mô tả hành vi:** Khi một người chơi bị biến đổi role (`Clone`, `WerewolfInfected`, `Vampire`, `IdentityRobber`, `Soul`) và được công khai role hiện tại, đọc `PlayerData.roleCodeOriginal` (`0x40`) và kích hoạt `PlayerController.ShowRevealRoleOriginalUI()` (`0x53CD014`) để hiển thị thêm role gốc ban đầu của họ trên card.
- **Tác động gameplay:** Giúp nhận biết ngay ai từng là role gốc nào trước khi bị chuyển phe (ví dụ: biết Tiên Tri hay Bảo Vệ vừa bị biến thành Ma Cà Rồng/Sói Nhiễm).
- **Cơ chế kỹ thuật & RVA:** `PlayerData.roleCodeOriginal` (`0x40`), `PlayerController.ShowRevealRoleOriginalUI` (`0x53CD014`), `RevealRoleOriginal` (`0x53CCE54`).
- **Server validation:** `CLIENT_SIDE_ONLY` (chỉ đọc & hiển thị field `roleCodeOriginal` đã được server gửi về client khi công khai).
- **Feasibility / Complexity:** `FEASIBLE_WITH_CONDITIONS` | `LOW`
- **Risks:** Thấp; cần kiểm tra `roleCodeOriginal > 1` và `roleCodeOriginal != roleCode` để không đè icon khi chưa bị chuyển đổi.

### `MOD-002` — Persistent Investigative Result Pinning (`Seer`/`AuraSeer`/`Detective`/`Inspector`/`BeastTamer`)
- **Nhóm can thiệp:** `INFORMATION_DISCLOSURE` / `CLIENT_SIDE_ONLY`
- **Mô tả hành vi:** Ghi nhận kết quả soi hợp lệ từ `RealTimeManagerPortal.ResponseAbilitySeerTrueSign` (`0x557AE80`), `ResponseAbilityAuraSeerTrueSense` (`0x557AFE0`), `ResponseAbilityDetective` (`0x557B058`), `ResponseAbilityInspector` (`0x557B0D4`), `ResponseAbilityBeastTamer` (`0x557B150`) và `PlayerController.OnSeerResponse`, ghim cố định nhãn phe/role lên card mục tiêu suốt trận.
- **Tác động gameplay:** Lưu giữ toàn bộ kết quả điều tra trên mặt bàn mà không bị mất sau khi đóng popup đêm.
- **Feasibility / Complexity:** `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` (cần xác minh layout các DTO transfer `SeerTrueSignData`...).

### `MOD-003` — Pre-Armed Vote & Last-Second Vote Switch (`Auto Vote`)
- **Nhóm can thiệp:** `GAME_ACTION_MANIPULATION`
- **Mô tả hành vi:** Cho phép khóa trước mục tiêu vote và gửi `SendVillagerVoteRequest` (`0x557E5FC`) hoặc `SendWerewolfVoteRequest` (`0x557E748`) ngay lập tức hoặc tự động khi `gameStageRemainTime <= threshold` và `nbSeatVoteChoose == 0`.
- **Tác động gameplay:** Giảm thao tác trượt, chủ động chốt phiếu cuối giây hoặc đổi phiếu tức thì.
- **Server validation:** `SERVER_VALIDATION_REQUIRED` (server kiểm tra sống/chết & pha Voting/Night).
- **Feasibility / Complexity:** `CONFIRMED_FEASIBLE` | `LOW`

### `MOD-004` — Role-Aware Ability Auto-Caster (`Auto Cast Ability`)
- **Nhóm can thiệp:** `GAME_ACTION_MANIPULATION`
- **Mô tả hành vi:** Đọc `InGameDataAdmin.abilityDay` (`0x88`), `abilityNight` (`0x8C`), `castedAbility` (`0x94`) và `PlayerController.get_IsLocalAbilityDisabled` (`0x53C557C`); gọi `RealTimeManagerPortal.CastAbilityRequest` (`0x557E414`) hoặc `PlayerController.InvokeAbility` (`0x53C95AC`) theo mục tiêu người dùng đã chọn sẵn, tự dừng khi `InGameEventManager.OnCastRejected` (`0x55FCA18`) báo lỗi.
- **Tác động gameplay:** Thực thi kỹ năng ngay đầu pha đêm/ngày trước khi đối thủ kịp phản ứng.
- **Feasibility / Complexity:** `FEASIBLE_WITH_CONDITIONS` | `MEDIUM`

### `MOD-005` — Blaster Bomb Auto-Pass Reflex (`Auto Pass Bomb`)
- **Nhóm can thiệp:** `GAME_ACTION_MANIPULATION`
- **Mô tả hành vi:** Theo dõi `InGameDataAdmin.blasterBombHolderIndex` (`0xE8`); khi bằng `playerControllerMine.SeatIndex`, tự động gọi `RealTimeManagerPortal.SendPassBlasterBombRequest` (`0x557E64C`) chuyền bom sang ghế mục tiêu còn sống.
- **Tác động gameplay:** Phản xạ chuyền bom tức thì, tránh nổ chết do thao tác chậm.
- **Feasibility / Complexity:** `FEASIBLE_WITH_CONDITIONS` | `LOW`

### `MOD-006` — Persistent Teammate Ability-Hint Retention (`Wolf`/`Bomber`/`Killer`)
- **Nhóm can thiệp:** `INFORMATION_DISCLOSURE` / `ADVANCED_IL2CPP_MODIFICATION`
- **Mô tả hành vi:** Khi đồng đội phe Sói / Bomber / Killer chọn mục tiêu (`LsWereWolfLeaderTarget` `0x150`, `LsBomberPlaceBombTarget` `0xD8`, `LsKillerStabTarget` `0xF8`, `OnSetWerewolfLeaderAbilityHintTarget`), game xóa hint khi kết thúc pha qua `OnHideAllTargetResponse` (`0x55FB770`) / `OnHideHindAllAbilityOtherPlayer` (`0x55F9B2C`). Module lưu giữ lịch sử mục tiêu đồng đội đã chỉ định qua các đêm.
- **Tác động gameplay:** Giúp phe Ác nhớ chính xác đồng đội từng đánh dấu ai ở các đêm trước để phối hợp đồng bộ.
- **Feasibility / Complexity:** `FEASIBLE_WITH_CONDITIONS` | `MEDIUM`

### `MOD-007` — Priority Mic Slot Grabber (`Auto Join Mic`)
- **Nhóm can thiệp:** `GAME_ACTION_MANIPULATION`
- **Mô tả hành vi:** Theo dõi `InGameDataAdmin.lsMicSeat` (`0xC0`) và `InGameEventManager.OnMicStatusChanged` (`0x55FC8C0`). Khi sang pha Thảo luận (`Day`) hoặc có ghế mic trống hợp lệ mà người chơi đang không bị khóa mic/chết, tự động gọi `RealTimeManagerPortal.SendClientJoinMicRequest(micIdx)` (`0x557E798`).
- **Tác động gameplay:** Giành suất nói mic đầu tiên trong phòng đông người (đặc biệt khi cần claim role gấp).
- **Feasibility / Complexity:** `FEASIBLE_WITH_CONDITIONS` | `LOW`

### `MOD-008` — Client-Side Silencer/Mute Diagnostic & Recovery Guard
- **Nhóm can thiệp:** `GAMEPLAY_STATE_MODIFICATION` / `CLIENT_SIDE_ONLY`
- **Mô tả hành vi:** Quan sát `PlayerData.isSilencerMuted` (`0x54`), `InGameDataAdmin.lsPlayerIdMute` (`0x140`) và `OnLeaveMicOnMineDead` (`0x55FD038`) để thông báo chính xác trạng thái bị Câm/Mute và tự động rời/khôi phục trạng thái mic client sạch khi hết hiệu ứng. (Không vượt quyền server moderation mute).
- **Feasibility / Complexity:** `CLIENT_SIDE_ONLY` | `LOW`

---

## PHẦN III — PRIORITY RANKING

| Rank | ID | Feature Name | Intervention Type | Feasibility | Complexity |
|---:|---|---|---|---|---|
| 1 | `MOD-003` | Pre-Armed Vote & Last-Second Vote Switch (`Auto Vote`) | `GAME_ACTION_MANIPULATION` | `CONFIRMED_FEASIBLE` | `LOW` |
| 2 | `MOD-004` | Role-Aware Ability Auto-Caster (`Auto Cast Ability`) | `GAME_ACTION_MANIPULATION` | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` |
| 3 | `MOD-005` | Blaster Bomb Auto-Pass Reflex (`Auto Pass Bomb`) | `GAME_ACTION_MANIPULATION` | `FEASIBLE_WITH_CONDITIONS` | `LOW` |
| 4 | `MOD-002` | Persistent Investigative Result Pinning | `INFORMATION_DISCLOSURE` | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` |
| 5 | `MOD-001` | Original-Role Reveal on Converted/Cloned Players | `INFORMATION_DISCLOSURE` | `FEASIBLE_WITH_CONDITIONS` | `LOW` |
| 6 | `MOD-007` | Priority Mic Slot Grabber (`Auto Join Mic`) | `GAME_ACTION_MANIPULATION` | `FEASIBLE_WITH_CONDITIONS` | `LOW` |
| 7 | `MOD-006` | Persistent Teammate Ability-Hint Retention | `INFORMATION_DISCLOSURE` | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` |
| 8 | `MOD-008` | Client-Side Mute State & Mic Recovery Guard | `GAMEPLAY_STATE_MODIFICATION` | `CLIENT_SIDE_ONLY` | `LOW` |

---

## PHẦN IV — REJECTED IDEAS

- **Đọc role ẩn của người chơi khác trong production khi chưa soi/lộ:** `NOT_FEASIBLE` (server không gửi `roleCode` xuống client).
- **Bỏ qua server cooldown hoặc ép sống lại / bỏ qua `isDead` phía server:** `NOT_FEASIBLE` (`SERVER_VALIDATION_REQUIRED`, server từ chối).
- **Vượt quyền moderation mute hoặc đọc chat kênh riêng không được server cấp:** `NOT_FEASIBLE` (server-authoritative).
- **Dashboard thống kê, countdown, chat search, theme selector:** Bị loại vì chỉ là QoL/UI, không phải gameplay modification.

---

## PHẦN V & VI — TOP FEATURES & RECOMMENDATION FOR USER APPROVAL

Đề xuất người dùng ưu tiên duyệt triển khai theo thứ tự giá trị thực chiến cao nhất:
1. **`MOD-003` (`Auto Vote`)** — `CONFIRMED_FEASIBLE`, `LOW` complexity, dùng trong 100% ván đấu.
2. **`MOD-004` (`Auto Cast Ability`)** — Tác động trực tiếp mọi role có kỹ năng đêm/ngày.
3. **`MOD-005` (`Auto Pass Bomb`)** — Phản xạ tức thì trong chế độ Blaster.
4. **`MOD-002` (`Persistent Investigative Pinning`)** & **`MOD-001` (`Original-Role Reveal`)** — Mở rộng trực tiếp sức mạnh cho các role điều tra và chế độ có chuyển đổi role.
5. **`MOD-007` (`Auto Join Mic`)** — Giành suất mic nhanh khi cần phản biện.
