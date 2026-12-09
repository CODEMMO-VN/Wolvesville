# FEASIBLE GAME FEATURE DISCOVERY — WOLVESVILLE TOOLKIT

- **Status:** `DISCOVERY_ONLY_AWAITING_APPROVAL` (No source code modified, no build/commit/push performed)
- **Baseline:** Branch `main`, Commit `878deaafae7cf126e85ab95dd03e7dba92f7b484`
- **Target IPA:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `UnityFramework` `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, Metadata v31)

---

## 1. Executive Summary

Khảo sát toàn bộ kiến trúc `WOLVESVILLE TOOLKIT` hiện tại (`Il2CppRuntimeBridge`, `MultiChannelChat`, `ShowAllPlayerRoles`, `SpamThrowItem`, `AdsControl`, `ToolkitDebugManager`) và đối chiếu trực tiếp với `dump/tool_based_il2cpp/dump.cs` của `Làng Sói 5.40.1196`. Kết quả xác định **7 tính năng khả thi (`WF-001` đến `WF-007`)** có dữ liệu thật trên client, không vượt quyền server, không giả lập dữ liệu và phù hợp tích hợp vào kiến trúc hiện tại.

---

## 2. Source Code Audit Summary

- **Runtime Bridge (`Source/Il2CppRuntimeBridge.m`):** Đã có sẵn hạ tầng `runOnMainThreadSync:`, `isUnityObjectAlive:`, `findActiveUnityObjectOfClass:`, `readInt32Field:`, `readBoolField:`, `readObjectField:`, `readStringField:` và đọc `InGameDataAdmin`, `PlayerController`, `ThrowItemsModel`, `InGameChatLogController`.
- **Các module hiện có:**
  - `MultiChannelChat`: Lọc & đồng bộ tin nhắn theo `VoiceChannel.Type` (`2..6`).
  - `ShowAllPlayerRoles`: Hiển thị role lên player card khi có `PlayerData.roleCode > 1` hoặc feed thử nghiệm hợp lệ.
  - `SpamThrowItem`: Tự động ném item qua `RealTimeManagerPortal.SendThrowItem` dùng `InGameDataAdmin.itemThrow` hoặc `ThrowItemsModel.listThrowItems`.
  - `AdsControl` & `ToolkitDebugManager`: Chẩn đoán trạng thái Ads SDK / policy và xuất ZIP debug 7 file.

---

## 3. Game Architecture Findings (`5.40.1196`)

- `InGameDataAdmin` (`TypeDefIndex: 4293`) lưu trực tiếp toàn bộ trạng thái trận hợp lệ của client: `numberNight`, `numberDay`, `gameStage`, `gameStageRemainTime`, `minimumMarkVoteDie`, `lsSeatDead`, `listRoleInMatchStatus`, `LsHistory`, các trường chọn mục tiêu (`nbSeatVoteChoose`, `nbSeatChoose1`, `nbSeatChoose2`, `persistentTargetSeat`, `seatImprisoned`, `blasterBombHolderIndex`), và `_realtimeConnectionState`.
- `ThrowItemsModel` (`TypeDefIndex: 5444`) giữ `listThrowItems` (`List<ItemThrow>`) và `listGiftItems`.
- `MessageLogInGame` (`TypeDefIndex: 4265`) giữ sẵn `typeChatLog` (`InGameLogChatType`, `TypeDefIndex: 4264`, giá trị `1..10` phân biệt chat thường, thông báo hệ thống, lộ role, chết/hồi sinh).

---

## 4. Candidate Feature List

- `WF-001`: **Live Match Telemetry & Phase Countdown** (Chức năng mới — Nhóm A)
- `WF-002`: **Match Role Deck & Remaining Roles Tracker** (Chức năng mới — Nhóm F/A)
- `WF-003`: **In-Match Stage Event Timeline (`LsHistory`)** (Chức năng mới — Nhóm A/G)
- `WF-004`: **Local Ability & Target Seat Inspector** (Chức năng mới — Nhóm E)
- `WF-005`: **Owned Throw-Item Selector & Inventory Panel** (Mở rộng `Spam Throw Item` — Nhóm D)
- `WF-006`: **Chat Search & System/Death Event Filter** (Mở rộng `Multi-Channel Chat` — Nhóm C)
- `WF-007`: **Toolkit Preset Profiles** (Mở rộng Settings — Nhóm G)

---

## 5. Detailed Feature Specifications & 6. Technical Evidence

### WF-001 — Live Match Telemetry & Phase Countdown
- **Mô tả:** Hiển thị trực tiếp trong tab `Dash` hoặc `TEST`: Ngày/Đêm thứ mấy (`Day N` / `Night N`), thời gian đếm ngược còn lại của giai đoạn (`gameStageRemainTime`), số người còn sống / đã chết, số phiếu tối thiểu cần để treo cổ (`minimumMarkVoteDie`), và trạng thái kết nối Realtime/Vivox.
- **Tác dụng thực tế:** Giúp người chơi theo dõi chính xác thời gian còn lại và ngưỡng phiếu biểu quyết mà không cần tự đếm.
- **Cơ chế dự kiến:** `Il2CppRuntimeBridge` đọc các field trên `InGameDataAdmin` trong cùng chu kỳ đồng bộ trận đấu -> cập nhật presenter hiển thị.
- **Bằng chứng kỹ thuật:** `InGameDataAdmin` (`TypeDefIndex: 4293`): `numberNight` (`0x68`), `numberDay` (`0x6C`), `minimumMarkVoteDie` (`0x70`), `gameStage` (`0x78`), `gameStageRemainTime` (`0x7C`), `lsSeatDead` (`0xB0`), `lsPlayerController` (`0x58`), `isReconnectingVivox` (`0x120`), `_realtimeConnectionState` (`0x178`).
- **Điều kiện hoạt động:** Chỉ hoạt động khi đang ở trong trận (`InGameDataAdmin` active, `!isQuitting`). Có thể kiểm thử logic bằng fixture.
- **Khả thi / Độ phức tạp / Rủi ro:** `FEASIBLE` | `LOW` | Rủi ro thấp (chỉ đọc field scalar/list trên main thread).

### WF-002 — Match Role Deck & Remaining Roles Tracker
- **Mô tả:** Hiển thị danh sách các role có mặt trong bộ bài của trận đấu hiện tại và trạng thái đã chết / chưa xác nhận của từng role trong deck (ví dụ: còn bao nhiêu Sói, Tiên tri, Bảo vệ...).
- **Tác dụng thực tế:** Hỗ trợ suy luận hợp lệ dựa trên danh sách role công khai của ván đấu mà game vốn cung cấp, không xâm phạm role ẩn của từng người chơi.
- **Cơ chế dự kiến:** Đọc `InGameDataAdmin.listRoleInMatchStatus` (`List<RoleStatusItem>`), map `RoleCode` qua `HiddenRolePlayerRecord.roleNameForRoleCode:`.
- **Bằng chứng kỹ thuật:** `InGameDataAdmin.listRoleInMatchStatus` (`0x40`), `LsGoodRole` (`0x30`), `LsUnknowRole` (`0x38`), `RoleStatusItem` (`TypeDefIndex: 5224`: `isDead` `0x10`, `roleCode` `0x14`, `index` `0x18`, `nbQuantity` `0x1C`).
- **Điều kiện hoạt động:** Đang trong trận; dữ liệu có sẵn trên client.
- **Khả thi / Độ phức tạp / Rủi ro:** `FEASIBLE` | `LOW` | Rủi ro thấp (dữ liệu công khai của ván đấu).

### WF-003 — In-Match Stage Event Timeline (`LsHistory`)
- **Mô tả:** Hiển thị dòng thời gian các giai đoạn đã qua trong trận (Night 1 -> Day 1 -> Voting 1...) cùng các sự kiện công khai đã xảy ra.
- **Tác dụng thực tế:** Giúp người chơi xem lại ai chết ở đêm nào hoặc sự kiện nào đã diễn ra trong trận dài.
- **Cơ chế dự kiến:** Đọc `InGameDataAdmin.LsHistory` (`List<StageRecord>`) và render danh sách tóm tắt theo thứ tự thời gian.
- **Bằng chứng kỹ thuật:** `InGameDataAdmin.LsHistory` (`0x160`), `StageRecord` (`TypeDefIndex: 3609`: `stage` `0x10`, `iteration` `0x14`, `lsStageEvent` `0x18`, `lsChatMessage` `0x20`).
- **Điều kiện hoạt động:** Cần xác minh thêm layout chi tiết của `StageEvent` khi có trận chạy thực tế trên thiết bị.
- **Khả thi / Độ phức tạp / Rủi ro:** `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` | Rủi ro trung bình (cần kiểm tra object `StageEvent` trên runtime).

### WF-004 — Local Ability & Target Seat Inspector
- **Mô tả:** Hiển thị rõ mục tiêu hiện tại của chính người chơi (ghế đang vote, ghế chọn kỹ năng 1/2, ghế bị nhốt bởi Jailer, hoặc ghế đang giữ bom Blaster nếu game công khai).
- **Tác dụng thực tế:** Tránh chọn nhầm mục tiêu khi thao tác nhanh cuối pha đêm/biểu quyết.
- **Cơ chế dự kiến:** Đọc các field target của local client trong `InGameDataAdmin` và đối chiếu tên/số ghế từ `lsPlayerController`.
- **Bằng chứng kỹ thuật:** `InGameDataAdmin` (`4293`): `abilityDay` (`0x88`), `abilityNight` (`0x8C`), `castedAbility` (`0x94`), `persistentTargetSeat` (`0x98`), `nbSeatVoteChoose` (`0x9C`), `nbSeatChoose1` (`0xA0`), `nbSeatChoose2` (`0xA4`), `seatImprisoned` (`0x124`), `blasterBombHolderIndex` (`0xE8`), `blasterBombRemainingTurn` (`0xE4`).
- **Điều kiện hoạt động:** Đang trong trận và có `lsPlayerController`.
- **Khả thi / Độ phức tạp / Rủi ro:** `FEASIBLE` | `LOW` | Rủi ro thấp (chỉ đọc dữ liệu local client).

### WF-005 — Owned Throw-Item Selector & Inventory Panel (Mở rộng `Spam Throw Item`)
- **Mô tả:** Hiển thị danh sách toàn bộ throw item đang sở hữu (tên `tem_name`, `item_id`, số lượng `owned`/`quantity`) và cho phép người dùng chọn chính xác item muốn ném thay vì chỉ tự động lấy item đầu tiên.
- **Tác dụng thực tế:** Chủ động chọn đúng item (cà chua, trứng, hoa hồng...) và biết trước số lượng còn lại.
- **Cơ chế dự kiến:** Mở rộng `Il2CppRuntimeBridge` đọc toàn bộ mảng `ThrowItemsModel.listThrowItems` trả về danh sách item hợp lệ -> `MiscManager` lưu `selectedThrowItemId` -> `SendThrowItem` ưu tiên item đã chọn.
- **Bằng chứng kỹ thuật:** `ThrowItemsModel` (`5444`): `listThrowItems` (`0x20`); `ItemThrow` (`5434`): `item_id` (`0x10`), `tem_name` (`0x18`), `quantity` (`0x20`), `isGift` (`0x30`), `owned` (`0x40`).
- **Điều kiện hoạt động:** Đang trong trận hoặc `ThrowItemsModel` đã khởi tạo.
- **Khả thi / Độ phức tạp / Rủi ro:** `FEASIBLE` | `LOW` | Rủi ro thấp (tái sử dụng hạ tầng `ThrowItemsModel` vừa xác minh).

### WF-006 — Chat Search & System/Death Event Filter (Mở rộng `Multi-Channel Chat`)
- **Mô tả:** Thêm bộ lọc nhanh theo loại log (`InGameLogChatType`: tin nhắn người chơi vs thông báo hệ thống/chết/lộ role) và từ khóa tìm kiếm trên `MultiChannelChatRepository`.
- **Tác dụng thực tế:** Khi chat trôi nhanh, người chơi dễ dàng lọc riêng thông báo chết/lộ role hoặc tìm tin nhắn theo tên người chơi.
- **Cơ chế dự kiến:** Mở rộng `MultiChannelChatFilterPolicy` lọc theo `MultiChannelChatMessage.logChatType` (`InGameLogChatType`) và query chuỗi trên `MultiChannelChatRepository`.
- **Bằng chứng kỹ thuật:** `InGameLogChatType` (`TypeDefIndex: 4264`: `me=1`, `other=2`, `system=3`, `info=4`, `stage=6`, `showRole=7`, `announceDeath=8`, `announceRevive=9`), `MessageLogInGame.typeChatLog` (`0x8C`), `MultiChannelChatMessage.logChatType` (đã có trong model).
- **Điều kiện hoạt động:** Hoạt động cùng `MultiChannelChatRepository` trong trận; kiểm thử được hoàn toàn bằng unit test.
- **Khả thi / Độ phức tạp / Rủi ro:** `FEASIBLE` | `LOW` | Rủi ro thấp.

### WF-007 — Toolkit Preset Profiles (Mở rộng Settings)
- **Mô tả:** Cho phép lưu/chuyển nhanh 2–3 preset cấu hình cá nhân (ví dụ: Preset Quan sát, Preset Đấu thường) cho trạng thái bật/tắt kênh chat, theme, launcher size, và target seat.
- **Tác dụng thực tế:** Không phải bật/tắt lại nhiều toggle mỗi lần đổi chế độ chơi.
- **Cơ chế dự kiến:** Lưu/khôi phục dictionary cấu hình qua `NSUserDefaults` phối hợp với `AdsControlSettings`, `MultiChannelChatManager`, `MiscSettings`.
- **Bằng chứng kỹ thuật:** Toàn bộ cấu hình hiện tại đều nằm trong `NSUserDefaults` (`AdsControlSettings`, `MultiChannelChatManager`, `MiscSettings`, `ToolkitDebugManager`).
- **Điều kiện hoạt động:** Hoạt động độc lập mọi lúc (Lobby & In-Match).
- **Khả thi / Độ phức tạp / Rủi ro:** `FEASIBLE` | `LOW` | Rủi ro rất thấp.

---

## 7. Feasibility Assessment & 8. Complexity and Risk Matrix

| ID | Feasibility | Complexity | Crash / Memory / Game Conflict Risk |
|---|---|---|---|
| `WF-001` | `FEASIBLE` | `LOW` | Thấp (đọc scalar/list sẵn có trên main thread) |
| `WF-002` | `FEASIBLE` | `LOW` | Thấp (dữ liệu deck công khai) |
| `WF-003` | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` | Trung bình (cần xác minh `StageEvent` trên runtime thật) |
| `WF-004` | `FEASIBLE` | `LOW` | Thấp (chỉ đọc local target state) |
| `WF-005` | `FEASIBLE` | `LOW` | Thấp (mở rộng `ThrowItemsModel` đã xác minh) |
| `WF-006` | `FEASIBLE` | `LOW` | Thấp (mở rộng `MultiChannelChatRepository`) |
| `WF-007` | `FEASIBLE` | `LOW` | Rất thấp (thuần `NSUserDefaults`) |

---

## 9. Dependencies and Compatibility

- `WF-001`, `WF-002`, `WF-003`, `WF-004` phụ thuộc `Il2CppRuntimeBridge` và `InGameDataAdmin` (`5.40.1196`).
- `WF-005` mở rộng trực tiếp `Spam Throw Item` (`ThrowItemsModel`).
- `WF-006` mở rộng trực tiếp `Multi-Channel Chat` (`MultiChannelChatRepository`).
- `WF-007` dùng `AdsControlSettings`, `MultiChannelChatManager`, `MiscSettings`.

---

## 10. Recommended Features for User Approval

Đề xuất ưu tiên triển khai theo giá trị sử dụng thực tế cao nhất và rủi ro thấp nhất:
1. **`WF-005` (Owned Throw-Item Selector)** — giải quyết ngay việc chọn đúng item muốn ném từ kho.
2. **`WF-001` (Live Match Telemetry & Phase Countdown)** — cung cấp đồng hồ đếm ngược, số sống/chết và ngưỡng vote theo thời gian thực.
3. **`WF-002` (Match Role Deck Tracker)** — theo dõi bộ bài role của ván đấu một cách hợp lệ.
4. **`WF-006` (Chat Search & System/Death Filter)** — lọc nhanh thông báo chết/lộ role khi chat trôi nhanh.

---

## 11. Features Rejected and Reasons

- **Đọc role ẩn của người chơi khác trong production:** `NOT_FEASIBLE` / Vi phạm giới hạn bảo mật (`SERVER_PROTECTED`, server không gửi cho client).
- **Đọc kênh chat riêng tư không được server gửi:** `NOT_FEASIBLE` (`NOT_DELIVERED`, server authorization).
- **Giả mạo mua item (`BuyWeapon`), tiền tệ hoặc `RemoveAds` IAP:** Bị loại hoàn toàn theo quy tắc an toàn.

---

## 12. Unknowns Requiring Further Investigation

- Cấu trúc chi tiết các field bên trong `StageEvent` (cho `WF-003`) và hành vi cập nhật `blasterBombHolderIndex` trong các chế độ chơi đặc biệt (cho `WF-004`) cần được xác nhận thêm khi chạy trên iPhone test.

---

## Bảng Tổng Hợp Bắt Buộc (Awaiting User Approval)

| ID | Feature Name | Description | Practical Benefit | Feasibility | Complexity |
|---|---|---|---|---|---|
| `WF-001` | Live Match Telemetry & Phase Countdown | Hiển thị Ngày/Đêm, đồng hồ `gameStageRemainTime`, số người sống/chết, ngưỡng vote `minimumMarkVoteDie` và trạng thái kết nối | Theo dõi nhịp trận đấu và ngưỡng treo cổ chính xác theo thời gian thực | `FEASIBLE` | `LOW` |
| `WF-002` | Match Role Deck & Remaining Roles Tracker | Hiển thị danh sách role có trong deck của ván đấu và số role đã lộ/chết từ `listRoleInMatchStatus` | Hỗ trợ suy luận hợp lệ theo bộ bài công khai của trận | `FEASIBLE` | `LOW` |
| `WF-003` | In-Match Stage Event Timeline | Hiển thị lịch sử các pha và sự kiện công khai của trận từ `InGameDataAdmin.LsHistory` | Xem lại diễn biến chết/hồi sinh theo từng đêm/ngày | `FEASIBLE_WITH_CONDITIONS` | `MEDIUM` |
| `WF-004` | Local Ability & Target Seat Inspector | Hiển thị ghế/mục tiêu đang chọn của local player (`nbSeatVoteChoose`, `nbSeatChoose1/2`, `seatImprisoned`, `blasterBombHolderIndex`) | Tránh chọn nhầm mục tiêu trước khi hết giờ | `FEASIBLE` | `LOW` |
| `WF-005` | Owned Throw-Item Selector & Inventory Panel | Liệt kê tất cả item đang sở hữu trong `ThrowItemsModel.listThrowItems` kèm số lượng và cho phép chọn item cần ném | Chủ động chọn đúng item muốn ném thay vì lấy mặc định item đầu tiên | `FEASIBLE` | `LOW` |
| `WF-006` | Chat Search & System/Death Event Filter | Lọc tin nhắn theo `InGameLogChatType` (hệ thống, chết, lộ role, chat thường) và tìm kiếm theo từ khóa | Tìm nhanh thông báo quan trọng khi phòng chat trôi nhanh | `FEASIBLE` | `LOW` |
| `WF-007` | Toolkit Preset Profiles | Lưu và chuyển nhanh 2–3 preset cấu hình cá nhân cho filter chat, target seat, theme và launcher | Chuyển đổi cấu hình nhanh giữa các chế độ chơi | `FEASIBLE` | `LOW` |
