# SPAM CHAT FEASIBILITY REPORT — WOLVESVILLE `5.41.1874`

**Baseline Target:**
- **Game:** Wolvesville `5.41.1874` (`com.Heallios.WerewolvesVoiceOnline`, build `54101874`)
- **UnityFramework:** ARM64, UUID `775a8a81-2326-33e2-9fdf-1ee33d79b989`, `cryptid=0`, SHA-256 `770825995bf12dd69b291ca6aabcf162702c6ca7b907a6996896c269e516ce0f`
- **global-metadata.dat:** Version `31`, SHA-256 `3acc0dd09845b05b29f6a24a1f6fe264e863534fe59e4fe459c8cdf23d68eba3`
- **Repository Baseline Commit:** `ffff13a3ee6a1f054fdaa6aab9f76244c32a6832` (`main`)
- **Verification Scope:** `STATIC VERIFIED` + `UNIT TEST VERIFIED` (module NOT implemented in `Source/`; `BUILD VERIFIED` and `RUNTIME VERIFIED` are **NOT** claimed for Spam Chat).

---

## 1. Các Class và Method Liên Quan (`5.41.1874`)

| Class (`TypeDefIndex`) | Member / Method | Offset / RVA | Vai trò |
|---|---|---|---|
| `InGameChatLogController` (`4575`) | `_lsMessageViewData` | Field `0x70` | `List<MessageLogViewData>` hiển thị trên chat UI |
| `InGameChatLogController` (`4575`) | `_inputField` (`MobileInputFieldNormal`) | Field `0x110` | Ô nhập nội dung chat gốc |
| `InGameChatLogController` (`4575`) | `OnSendChatMessageClicked` (`StringEvent`) | Field `0x138` | Event phát chuỗi người dùng muốn gửi |
| `InGameChatLogController` (`4575`) | `SendChatClick()` | RVA `0x5CA6204` | Đọc `MobileInputFieldNormal.get_Text`, kiểm tra keyboard/input, khởi chạy `DelaySendMessageClickBtn` |
| `InGameChatLogController` (`4575`) | `DelaySendMessageClickBtn()` | RVA `0x5CA6324` | Coroutine debounce click gửi tin nhắn |
| `InGameChatLogController` (`4575`) | `OnReceivedChatMessage` | RVA `0x5CA3CB0` | Lọc sender bị chặn (`IsInGameSenderBlocked` `0x5CA430C`), xử lý text |
| `InGameChatLogController` (`4575`) | `AddChatLogInGame(MessageLogInGame)` | RVA `0x5CA4530` | Thêm vào view data hiện có hoặc tạo mới |
| `InGameChatLogController` (`4575`) | `AddNewMessage(MessageLogInGame)` | RVA `0x5CA50C8` | Tạo `MessageLogViewData` (`0x58660E8`) và thêm row mới |
| `InGameChatLogController` (`4575`) | `Reload()` | RVA `0x5CA5AAC` | Reload `EnhancedScroller` |
| `GameMiscController` | `OnSendChatMessageClicked(string)` | RVA `0x5C6FCF4` | Kiểm tra điều kiện gửi (`ClientRoleSetting.TalksWithTheDead` `0x59F52FC`), tạo `MessageLogInGame`, gọi `OnRequestSendChatInGame` (`0x118`) |
| `InGameController` | `OnSendChatMessageClicked(string)` | RVA `0x5CB7328` | Điều phối sự kiện click gửi chat |
| `InGameController` | `OnRequestSendChatInGame(MessageLogInGame)` | RVA `0x5CB7480` | Tail-call sang `RealTimeManagerPortal.SendChatMessage` |
| `RealTimeManagerPortal` (`4310`) | `SendChatMessage(MessageLogInGame)` | RVA `0x5C33B1C` | Lọc số điện thoại (`ChatContentFilter.MaskOutgoingWithPhone` `0x584BAD4`), tạo `InGameChatMessageData`, gửi `ClientOpCode.ActionSendMessage = 13` |
| `RealTimeManagerPortal` (`4310`) | `SendSoulBroadcast(string)` | RVA `0x5C305C0` | Gửi tin nhắn Soul Broadcast (`ClientOpCode.ActionSoulBroadcast = 20`) |
| `RealTimeManagerPortal` (`4310`) | `ResponseChatMessage(InGameChatMessageData)` | RVA `0x5C32F44` | Nhận packet chat từ server (`WaitHasPlayerControllerMine` `0x5CAA9F4`) |
| `RealTimeManagerPortal` (`4310`) | `CreateMessageLog(InGameChatMessageData)` | RVA `0x5C3302C` | Chuyển `InGameChatMessageData` thành `MessageLogInGame` (`0x5CA29EC`) |
| `RealtimeServerPortal` | `SendRealTimeRequest(...)` | RVA `0x58D9754` | Tầng transport thực tế đẩy packet lên realtime server |

---

## 2. Call Graph Gửi & Nhận Chat (ARM64 BL Trace)

### 2.1 Luồng Gửi (Outgoing TX)
```text
InGameChatLogController.SendChatClick() [0x5CA6204]
  ├─ MobileInputFieldNormal.get_Text() [0x6597DA8]
  ├─ NativeKeyboardController.CheckNotHide() [0x59F6414]
  ├─ PopupManager.ShowNotice() [0x59AB714] (nếu input không hợp lệ)
  └─ DelaySendMessageClickBtn [0x5CA6324 -> 0x5CA8554] -> OnSendChatMessageClicked (0x138)
       └─ GameMiscController.OnSendChatMessageClicked(string) [0x5C6FCF4]
            ├─ ClientRoleSetting.TalksWithTheDead() [0x59F52FC]
            ├─ MessageLogInGame..ctor() [0x5CA29EC] + GetServerEstimateDateTimeAsTimestamp() [0x5F156CC]
            └─ OnRequestSendChatInGame (0x118)
                 └─ InGameController.OnRequestSendChatInGame(MessageLogInGame) [0x5CB7480]
                      └─ (B tail) RealTimeManagerPortal.SendChatMessage(MessageLogInGame) [0x5C33B1C]
                           ├─ ChatContentFilter.MaskOutgoingWithPhone() [0x584BAD4]
                           ├─ InGameChatMessageData..ctor() [0x5F291D4]
                           ├─ Utilities.SerializeObject() [0x5F1D8C8]
                           └─ (B tail) RealtimeServerPortal.SendRealTimeRequest() [0x58D9754] (OpCode 13)
```

### 2.2 Luồng Nhận & Hiển Thị Tin Nhắn Bản Thân (Incoming RX -> UI)
```text
RealtimeServer -> RealTimeManagerPortal.ResponseChatMessage(InGameChatMessageData) [0x5C32F44]
  ├─ InGameDataAdmin.WaitHasPlayerControllerMine() [0x5CAA9F4]
  └─ RealTimeManagerPortal.CreateMessageLog(InGameChatMessageData) [0x5C3302C]
       └─ MessageLogInGame..ctor() [0x5CA29EC]
            └─ InGameChatLogController.OnReceivedChatMessage() [0x5CA3CB0]
                 ├─ InGameChatLogController.IsInGameSenderBlocked() [0x5CA430C]
                 ├─ AddChatLogInGame(MessageLogInGame) [0x5CA4530]
                 │    ├─ AddSameChatTypeToExistedChatIfNeeded() [0x5CA5004]
                 │    └─ AddNewMessage() [0x5CA50C8] -> MessageLogViewData.Add() [0x5866358]
                 └─ Reload() [0x5CA5AAC]
```
**Quan sát quan trọng:** Tin nhắn của chính người chơi chỉ xuất hiện trên UI sau khi server broadcast lại qua `ResponseChatMessage` (`0x5C32F44`) (hoặc được controller ghép vào log sau khi nhận phản hồi). Vì vậy không được coi việc gọi `SendChatMessage` là đã hiển thị trên UI.

---

## 3. Cấu Trúc Message

### `MessageLogBase` (`TypeDefIndex: 1332`) & `MessageLogInGame` (`TypeDefIndex: 4560`)
- `MessageLogBase`: `id` (`0x20`), `playerId` (`0x28`), `message` (`0x30`), `content` (`0x38`), `displayName` (`0x40`), `requestId` (`0x60`), `_isDummy` (`0x68`).
- `MessageLogInGame`: `seatIdx` (`0x7C`), `isDead` (`0x80`), `isHideSeat` (`0x81`), `isSoulBroadcast` (`0x82`), `stage` (`0x84`), `chanel` (`0x88`), `typeChatLog` (`0x8C`), `timestamp` (`0x90`), `blockRevealKey` (`0x98`).

### `InGameChatMessageData` (`TypeDefIndex: 6528`)
- `message` (`0x10`), `seatIdx` (`0x18`), `isDead` (`0x1C`), `isHideSeat` (`0x20`), `stage` (`0x24`), `chanel` (`0x28`), `timestamp` (`0x30`), `snitchingStatus` (`0x38`), `afkWarningStatus` (`0x3C`), `chatWarnReason` (`0x40`).

---

## 4. Channel & Opcode Liên Quan

- `ClientOpCode.ActionSendMessage = 13` (gửi tin nhắn chat trong trận qua `SendChatMessage` tại `0x5C33B1C`).
- `ClientOpCode.ActionSoulBroadcast = 20` (gửi Soul Broadcast qua `SendSoulBroadcast` tại `0x5C305C0`).
- Các giá trị channel trong trận: `Public = 2`, `Werewolves = 3`, `InJail = 4`, `InBed = 5`, `Hell = 6`.
- Kênh gửi thực tế phụ thuộc vào trạng thái hiện tại của người chơi (còn sống/chết, bị giam, trong giường, vai trò có quyền chat đêm hay không) do `GameMiscController.OnSendChatMessageClicked` và **server** kiểm tra.

---

## 5. Điều Kiện Gửi & Giới Hạn Server

Bằng chứng từ `stringliteral.json` và `InGameChatMessageData` trên `5.41.1874`:
- **Server-side Anti-Spam & Rate Limit:** Tồn tại các mã/chuỗi cảnh báo chính thức:
  - `CHAT_SEND_COOLDOWN_WAIT`
  - `CHAT_SPAM_WARNING` / `Send chat: spam warning received (CHAT_SPAM_WARNING)`
  - `SPAM_WARNING_MESSAGE`
  - `SPAM_FORCE_QUIT_MESSAGE` (nguy cơ bị kick/force quit nếu spam vượt ngưỡng)
  - `RATE_LIMIT`
  - `InGameChatMessageData.chatWarnReason` (`0x40`) mang lý do cảnh báo từ server.
- **Client-side Guard:** `InGameChatLogController.DelaySendMessageClickBtn` (`0x5CA6324`) debounce thao tác bấm nút, và `GameMiscController.OnSendChatMessageClicked` kiểm tra quyền chat theo stage/role (`TalksWithTheDead`, v.v.).
- **Ngưỡng số lượng/giây chính xác của server:** Không lưu cố định trong binary client -> `UNKNOWN` (do server cấu hình động).

---

## 6. Bảng Đánh Giá Khả Năng (Section 4)

| Hạng mục | Kết quả | Ghi chú kỹ thuật |
|---|---|---|
| Xác định hàm gửi chat | `VERIFIED` | `RealTimeManagerPortal.SendChatMessage(MessageLogInGame)` (`0x5C33B1C`) & `GameMiscController.OnSendChatMessageClicked(string)` (`0x5C6FCF4`) |
| Xác định cấu trúc message | `VERIFIED` | `MessageLogInGame` (`4560`), `MessageLogBase` (`1332`), `InGameChatMessageData` (`6528`) |
| Xác định channel | `VERIFIED` | `MessageLogInGame.chanel` (`0x88`) / `InGameChatMessageData.chanel` (`0x28`), `Public=2`, `Werewolves=3`, `InJail=4`, `InBed=5`, `Hell=6` |
| Gửi tin nhắn lặp trong môi trường test | `UNKNOWN` | Chưa thực thi trên thiết bị thật / staging `5.41.1874` (`UNIT TEST VERIFIED` chỉ trên mô phỏng) |
| Xác định giới hạn gửi | `VERIFIED` (cơ chế) / `UNKNOWN` (ngưỡng số học) | Xác nhận có `CHAT_SEND_COOLDOWN_WAIT`, `CHAT_SPAM_WARNING`, `SPAM_FORCE_QUIT_MESSAGE`, `RATE_LIMIT`, `chatWarnReason`; ngưỡng cụ thể nằm ở server |
| Nhận phản hồi xác nhận gửi | `VERIFIED` | `RealTimeManagerPortal.ResponseChatMessage` (`0x5C32F44`) mang `InGameChatMessageData` + `chatWarnReason` (`0x40`) |
| Hiển thị tin nhắn của bản thân | `VERIFIED` | Qua `CreateMessageLog` -> `OnReceivedChatMessage` -> `AddChatLogInGame` -> `Reload` |
| Tương thích nhiều phiên bản | `VERIFIED` (khi resolve động) | `Il2CppRuntimeBridge` resolve theo tên class/method/field nên bền vững giữa `5.40.1196` và `5.41.1874`, không hardcode RVA |

### Phân biệt 4 trạng thái bắt buộc
1. **Client tạo yêu cầu (`ClientCreated`):** Khởi tạo `MessageLogInGame` từ nội dung + channel hợp lệ.
2. **Yêu cầu được gửi đi (`Dispatched`):** Gọi `RealTimeManagerPortal.SendChatMessage` -> `SendRealTimeRequest` (`OpCode 13`).
3. **Server chấp nhận (`ServerAccepted`):** Nhận `ResponseChatMessage` không chứa `chatWarnReason` / `CHAT_SPAM_WARNING` / `RATE_LIMIT`.
4. **Tin nhắn xuất hiện trên giao diện (`DisplayedInUI`):** `InGameChatLogController.AddChatLogInGame` + `Reload` render dòng mới lên `EnhancedScroller`.

---

## 7. Những Phần Chưa Xác Minh (`UNVERIFIED`)

1. Ngưỡng rate-limit chính xác (số tin nhắn / giây) trước khi server trả `CHAT_SPAM_WARNING` hoặc `SPAM_FORCE_QUIT_MESSAGE` trên `5.41.1874`.
2. Hành vi thực tế khi gọi trực tiếp `GameMiscController.OnSendChatMessageClicked(string)` vs `RealTimeManagerPortal.SendChatMessage(MessageLogInGame)` trên thiết bị iOS thật (Main Unity Thread vs GCD timer).
3. Chưa có `BUILD VERIFIED` hay `RUNTIME VERIFIED` cho module Spam Chat vì module chưa được viết vào `Source/`.

---

## 8. Thiết Kế Giao Diện & Lifecycle Đề Xuất (Section 5 & 6)

- **Vị trí UI:** Một section độc lập trong tab hiện có của `WOLVESVILLE TOOLKIT` (giữ nguyên layout, không tạo launcher thứ hai, không thêm Debug UI, **không dùng emoji**).
- **Controls:**
  - `Enable / Disable` toggle
  - `Message Content` input field (trim rỗng, giới hạn độ dài)
  - `Repeat Count` stepper/slider (giới hạn cứng `1..20`, **không gửi vô hạn**)
  - `Interval` slider (`1.0s..30.0s`, tôn trọng rate limit)
  - `Progress`: `sent_count / repeat_count`
  - `Status`: `Idle`, `Running`, `Completed`, `Stopped`, `Rejected`
  - `Stop` button: dừng ngay lập tức
- **Lifecycle & Safety:**
  - Tự động `Stop` và cleanup timer khi: tắt module, thoát trận, đổi scene về Home, mất kết nối (`_realtimeConnectionState`), hoặc nhận `CHAT_SPAM_WARNING` / `SPAM_FORCE_QUIT_MESSAGE`.
  - Luôn khóa theo channel hợp lệ hiện tại của local player, không tự ý đổi sang channel không được phép.

---

## 9. Kết Quả Kiểm Thử (`Tests/test_spam_chat_feasibility.py`)

Chạy cục bộ (`UNIT TEST VERIFIED` trên mô phỏng state-machine):
```text
Ran 9 tests in 0.001s

OK
```
Bao phủ đầy đủ 9 kịch bản: validate nội dung rỗng, giới hạn `repeat_count`, giới hạn `interval`, `Stop` ngay lập tức, dừng khi server từ chối (`CHAT_SPAM_WARNING` -> `Rejected`), mất kết nối, tắt module giữa chừng, chặn gửi nhầm channel, và tách biệt 4 trạng thái `ClientCreated` -> `Dispatched` -> `ServerAccepted` -> `DisplayedInUI`.

---

## 10. Kết Luận

**Kết luận: `PARTIAL` (KHẢ THI CÓ ĐIỀU KIỆN — CHỈ TRIỂN KHAI KHI CÓ GIỚI HẠN AN TOÀN & ĐƯỢC PHÉP)**

- **Lý do khả thi:** Toàn bộ luồng TX (`GameMiscController.OnSendChatMessageClicked` -> `RealTimeManagerPortal.SendChatMessage` `0x5C33B1C` -> `ClientOpCode.ActionSendMessage = 13`) và luồng RX (`ResponseChatMessage` `0x5C32F44` -> `AddChatLogInGame` `0x5CA4530`) đều đã được xác minh tĩnh trên `5.41.1874`.
- **Lý do `PARTIAL`:** Server kiểm soát chặt anti-spam (`CHAT_SEND_COOLDOWN_WAIT`, `CHAT_SPAM_WARNING`, `SPAM_FORCE_QUIT_MESSAGE`, `RATE_LIMIT`), ngưỡng rate-limit thực tế nằm ở backend (`UNKNOWN`), và module chưa được kiểm thử runtime trên môi trường staging/thiết bị thật.
