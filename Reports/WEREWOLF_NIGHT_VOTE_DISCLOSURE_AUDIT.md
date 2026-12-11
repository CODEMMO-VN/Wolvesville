# WEREWOLF NIGHT VOTE DISCLOSURE AUDIT — WOLVESVILLE `5.41.1874`

**Target:** Wolvesville `5.41.1874` (`com.Heallios.WerewolvesVoiceOnline`, build `54101874`)  
**UnityFramework:** ARM64, UUID `775a8a81-2326-33e2-9fdf-1ee33d79b989`, `cryptid=0`  
**Repository Baseline:** `5fd0ff9` (`main`)  
**Audit Mode:** Security Research & Reverse Engineering Only (không chỉnh sửa `Source/` hoặc UI).

---

## 1. Danh Sách Class và Method Liên Quan (`STATIC VERIFIED`)

| Class (`TypeDefIndex`) | Member / Method | Offset / RVA | Vai trò |
|---|---|---|---|
| `ClientOpCode` (`6525`) | `ActionWerewolfVote = 4` | Enum const `4` | Opcode gửi phiếu vote ban đêm của phe Sói |
| `RealTimeManagerPortal` (`4310`) | `SendWerewolfVoteRequest(int seatIdx)` | RVA `0x5C33920` | Gửi vote Sói lên server (qua `RefuseSeatScopedActionWhenSpectating` `0x5C333C0`) |
| `RealTimeManagerPortal` (`4310`) | `OnUpdateWerewolfChannel` | Field `0x90` | `UnityEvent<PlayerWerewolfData>` phát dữ liệu kênh Sói vào match controller |
| `RealTimeManagerPortal` (`4310`) | `UpdateWerewolfChannelPatch(WerewolfData)` | RVA `0x5C32A80` | Giải mã `WerewolfData.lsPlayerData` thành `PlayerWerewolfData` |
| `RealTimeManagerPortal` (`4310`) | `UpdateLittleGirlChannelPatch(LittleGirlData)` | RVA `0x5C3129C` | Giải mã `LittleGirlData.lsPlayerData` cho riêng vai Cô Bé Quàng Khăn Đỏ |
| `RealTimeManagerPortal` (`4310`) | `ServerUpdatePublicChannelPatch(PublicData)` | RVA `0x5C3154C` | Giải mã `PublicData` gửi chung cho toàn bộ người chơi |
| `RealtimeServerPortal` | `UPDATE_WEREWOLF_DATA` (`"UpdateWerewolfData"`) | Event string | Tên sự kiện realtime riêng cho kênh Sói |
| `RealtimeServerPortal` | `OnUpdateWerewolfData(PacketSentToPlayer)` | RVA `0x58DADC4` | Handler nhận packet kênh Sói |
| `RealtimeServerPortal` | `OnUpdatePublicData(PacketSentToPlayer)` | RVA `0x58DE9AC` / `48299` | Handler nhận packet công khai |
| `WerewolfData` (`6500`) | `lsPlayerData`, `micData` | `0x10`, `0x18` | Transfer DTO kênh Sói (`List<Dictionary<PlayerWerewolf, int>>`) |
| `PlayerWerewolfData` (`2871`) | `seatIndex`, `werewolfVotingIndex`, `werewolfVotedCount`, `roleNow` | `0x10`, `0x14`, `0x18`, `0x1C` | Model client lưu vote của phe Sói |
| `LittleGirlData` (`6488`) | `lsPlayerData` | `0x10` | Transfer DTO riêng cho Little Girl (`List<Dictionary<PlayerLittleGirl, int>>`) |
| `PublicData` (`6494`) | `lsPlayerData`, `votingData` | `0x28`, `0x40` | Transfer DTO công khai (`List<Dictionary<PlayerPublic, int>>`) |
| `PlayerController` (`2864`) | `OnUpdateWerewolfChanel(PlayerWerewolfData)` | `81483` | Cập nhật UI/trạng thái vote Sói trên card người chơi |
| `InGameController` | `OnUpdateWerewolfChannel(PlayerWerewolfData)` | `131747` | Điều phối `PlayerWerewolfData` tới `PlayerController` |

---

## 2. Call Graph Gửi và Nhận Vote (`STATIC VERIFIED` — ARM64 BL Trace)

### 2.1 Luồng Gửi Vote Sói (TX)
```text
InGameController.OnWerewolfVoteRequest(int nbSeat)
  └─ RealTimeManagerPortal.SendWerewolfVoteRequest(int seatIdx) [0x5C33920]
       └─ RefuseSeatScopedActionWhenSpectating(ClientOpCode.ActionWerewolfVote = 4) [0x5C333C0]
            └─ SendSeatScopedAction(ClientOpCode.ActionWerewolfVote, seatIdx)
```

### 2.2 Luồng Nhận Vote Sói (RX — Chỉ Kênh Sói)
```text
Server ("UpdateWerewolfData")
  └─ RealtimeServerPortal.OnUpdateWerewolfData(PacketSentToPlayer) [0x58DADC4]
       └─ RealTimeManagerPortal.UpdateWerewolfChannelPatch(WerewolfData) [0x5C32A80]
            ├─ PlayerWerewolfData..ctor() [0x5AC7E7C]
            ├─ Đọc Dictionary<PlayerWerewolf, int> (SeatIndex=1, WerewolfVotingIndex=2, WerewolfVotedCount=3, RoleNow=4)
            └─ OnUpdateWerewolfChannel (0x90) -> UnityEvent<object>.Invoke [0x46B8908]
                 └─ InGameController.OnUpdateWerewolfChannel(PlayerWerewolfData)
                      └─ PlayerController.OnUpdateWerewolfChanel(PlayerWerewolfData)
```

---

## 3. Cấu Trúc Dữ Liệu Vote (`STATIC VERIFIED`)

### `PlayerWerewolf` (`TypeDefIndex: 6501`)
- `SeatIndex = 1`
- `WerewolfVotingIndex = 2` (ghế mà Sói đang bỏ phiếu chọn)
- `WerewolfVotedCount = 3` (tổng số phiếu Sói đang dồn vào ghế đó)
- `RoleNow = 4`
- `InfectedAbility = 5`

### `PlayerWerewolfData` (`TypeDefIndex: 2871`)
- `seatIndex` (`0x10`)
- `werewolfVotingIndex` (`0x14`)
- `werewolfVotedCount` (`0x18`)
- `roleNow` (`0x1C`)

### `PlayerLittleGirl` (`TypeDefIndex: 6489`)
- `SeatIndex = 1`
- `WerewolfVotedCount = 2` (chỉ có số phiếu, **không có** `WerewolfVotingIndex`)

### `PlayerPublic` (`TypeDefIndex: 6495`)
- Chỉ có `VillagerVotingIndex = 4` và `VillagerVotedCount = 5` (vote treo cổ ban ngày), `SeatIndex = 1`, `IsAlive = 6`, `RolePublic = 8`, `DeadCause = 7`, v.v.
- **Hoàn toàn KHÔNG có** `WerewolfVotingIndex` hay `WerewolfVotedCount`.

---

## 4. Các Field Chứa Thông Tin Người Vote và Mục Tiêu Vote

- **Người bỏ phiếu & mục tiêu cụ thể (`WerewolfVotingIndex = 2`, `WerewolfVotedCount = 3`):** Chỉ nằm trong `WerewolfData` -> `PlayerWerewolfData`.
- **Chỉ số lượng phiếu trên mục tiêu (`WerewolfVotedCount = 2`):** Nằm trong `LittleGirlData` (dành riêng cho vai Little Girl khi được server gửi `UpdateLittleGirlData`).
- **Dân thường (`PublicData` / `PrivateData`):** Không tồn tại field nào chứa `WerewolfVotingIndex` hoặc `WerewolfVotedCount`.

---

## 5. So Sánh Dữ Liệu Client Phe Sói vs Phe Dân

| Thành phần | Scenario A — Tài khoản Phe Sói | Scenario B — Tài khoản Phe Dân (thường) |
|---|---|---|
| `PublicData` (`UpdatePublicData`) | Nhận `PlayerPublic` (chỉ vote ban ngày) | Nhận `PlayerPublic` (chỉ vote ban ngày) |
| `PrivateData` (`UpdatePrivateData`) | Nhận trạng thái bản thân | Nhận trạng thái bản thân (không có vote Sói) |
| `WerewolfData` (`UpdateWerewolfData`) | **Có** (`PlayerWerewolfData`: ai vote ai & tổng phiếu) | **Không** (kênh riêng phe Sói; server không gửi cho Dân) |
| `LittleGirlData` (`UpdateLittleGirlData`) | Không | Chỉ gửi nếu tài khoản giữ vai Little Girl (chỉ có `WerewolfVotedCount`) |

---

## 6. Đánh Giá Theo 8 Trạng Thái (Section 6)

| Trường hợp | Đánh giá cho Phe Dân thường | Phân loại bằng chứng |
|---|---|---|
| `SERVER_DATA_PRESENT` | Không quan sát thấy cơ chế gửi về client Dân | `UNVERIFIED` (runtime wire capture) / `STATIC VERIFIED` (về mặt schema) |
| `CLIENT_MODEL_PRESENT` | **Không có** trong `PublicData` / `PrivateData` | `STATIC VERIFIED` |
| `MEMORY_PRESENT` | **Không có** `PlayerWerewolfData` nếu không nhận `UpdateWerewolfData` | `STATIC VERIFIED` + `UNIT TEST VERIFIED` |
| `UI_HIDDEN` | **Sai** — không phải dữ liệu có sẵn nhưng bị UI giấu | `STATIC VERIFIED` |
| `PARTIAL_DATA` | Chỉ tồn tại cho vai đặc biệt `LittleGirl` (`WerewolfVotedCount`), không cho Dân thường | `STATIC VERIFIED` |
| `RESULT_ONLY` | Dân chỉ thấy kết quả sáng hôm sau qua `PublicData` (`IsAlive`, `DeadCause`) | `STATIC VERIFIED` |
| `SERVER_SIDE_ONLY` | Vote ban đêm của Sói được xử lý phía server và chỉ đồng bộ kênh Sói | `STATIC VERIFIED` (client schema) / `INFERRED` (server enforcement) |
| `NOT_OBSERVED` | Chưa có packet capture runtime trên server live `5.41.1874` | `UNVERIFIED` |

---

## 7. Kiểm Tra UI Filtering (`STATIC VERIFIED`)

Không phải trường hợp `UI_HIDDEN`: `PlayerPublic` (`TypeDefIndex: 6495`) và `PlayerPrivate` (`TypeDefIndex: 6493`) **không định nghĩa** các key `WerewolfVotingIndex` / `WerewolfVotedCount`. Hàm giải mã `UpdateWerewolfChannelPatch` (`0x5C32A80`) chỉ chạy khi `RealtimeServerPortal.OnUpdateWerewolfData` (`0x58DADC4`) nhận được gói `"UpdateWerewolfData"`.

---

## 8. Bằng Chứng & Kiểm Thử (`Tests/test_werewolf_night_vote_disclosure.py`)

Đã tạo và chạy thành công 9 kịch bản kiểm thử đơn vị/mô phỏng (`UNIT TEST VERIFIED`):
```text
Ran 9 tests in 0.001s

OK
```
Xác nhận: giải mã `WerewolfData`, không có field vote Sói trong `PlayerPublic`, client Dân không có dữ liệu vote Sói, client Sói có đầy đủ, cập nhật trước/sau vote, dọn sạch khi chuyển ngày/đêm và reset trận, bỏ qua khi controller bị hủy.

---

## 9. Đánh Giá Khả Năng Xây Dựng Prototype `WolfVoteInspector`

**Không xây dựng / Không triển khai:** Vì `STATIC VERIFIED` xác nhận client phe Dân không sở hữu dữ liệu vote ban đêm của phe Sói trong `PublicData` hoặc `PrivateData`, mọi prototype hiển thị vote Sói cho tài khoản Dân sẽ hoặc là dữ liệu rỗng, hoặc là suy đoán giả. Do đó giữ nguyên không thêm module vào `Source/`.

---

## 10. Các Câu Hỏi Chưa Được Xác Minh (`UNVERIFIED`)

- Chưa bắt gói tin runtime (`PacketSentToPlayer`) trực tiếp từ server staging/production `5.41.1874` khi chơi tài khoản Dân so với tài khoản Sói để kiểm chứng 100% rằng server không cấu hình nhầm quyền phát `"UpdateWerewolfData"`.

---

## Kết Luận Cuối Cùng

**`NO CLIENT DATA FOUND`** (trên phân tích tĩnh binary/metadata `5.41.1874` + kiểm thử mô phỏng).

Khi tài khoản là **Dân thường**, toàn bộ luồng dữ liệu công khai (`PublicData` / `PlayerPublic`) và riêng tư (`PrivateData` / `PlayerPrivate`) trong client Wolvesville `5.41.1874` **không chứa thông tin vote ban đêm của phe Sói**. Dữ liệu `WerewolfVotingIndex` và `WerewolfVotedCount` chỉ tồn tại trong kênh riêng `"UpdateWerewolfData"` (`WerewolfData` -> `PlayerWerewolfData`) dành cho phe Sói (và `WerewolfVotedCount` riêng trong `"UpdateLittleGirlData"` cho vai Little Girl).
