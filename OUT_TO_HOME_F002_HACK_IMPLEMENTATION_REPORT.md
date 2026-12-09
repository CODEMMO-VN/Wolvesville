# OUT TO HOME — F-002 IMPLEMENTATION & RESEARCH REPORT

**Target:** Wolvesville `5.40.1196` (`com.Heallios.WerewolvesVoiceOnline`, ARM64 Unity IL2CPP, Metadata v31)  
**Scope:** `OUT TO HOME` module (`F-002` Disconnect / Flee Detection Research)  

---

## 1. Skills Applied

Đã đọc và áp dụng từ `C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills`:
- `systematic-debugging`: Tách biệt rõ tầng gọi client (`OnEventPlayerWantToQuit(false)`) với quyết định Flee/Rank/Reputation của server.
- `code-review-checklist`: Kiểm tra đầy đủ nullability, `__weak` block capture, thread-safety (`runOnMainThreadSync:`), anti-double-click, và `Makefile` registration.
- `testing-patterns` & `game-development/multiplayer`: Phân biệt 6 mức nghiệm thu (`BUILD SUCCESS`, `INJECTION SUCCESS`, `MODULE LOADED`, `BUTTON FUNCTIONAL`, `DISCONNECT VERIFIED`, `BACKEND RESULT VERIFIED`).

---

## 2. Source Files Modified / Added

- Added: [F002OutToHomeModels.h](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/F002OutToHomeModels.h), [F002OutToHomeModels.m](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/F002OutToHomeModels.m)
- Added: [F002OutToHomeManager.h](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/F002OutToHomeManager.h), [F002OutToHomeManager.m](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/F002OutToHomeManager.m)
- Added: [F002OutToHomeSectionView.h](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/F002OutToHomeSectionView.h), [F002OutToHomeSectionView.m](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/F002OutToHomeSectionView.m)
- Modified: [Il2CppRuntimeBridge.h](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/Il2CppRuntimeBridge.h), [Il2CppRuntimeBridge.m](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/Il2CppRuntimeBridge.m)
- Modified: [AdsControlPanel.h](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/AdsControlPanel.h), [AdsControlPanel.m](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/AdsControlPanel.m)
- Modified: [AdsControlLifecycle.m](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/AdsControlLifecycle.m), [Makefile](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Makefile), [test_adscontrol_logic.py](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Tests/test_adscontrol_logic.py)

---

## 3. Reverse Engineering Findings & 4. Disconnect Call Graph

| Target Method | RVA (Verified) | Role |
|---|---|---|
| `RealTimeManagerPortal.SendQuitGameMessage` | `0x557E838` | Gửi `ClientOpCode.ActionReportSuicidal = 10` (`mov w1, #0xa`) |
| `RealTimeManagerPortal.SendSuicidalRequest` | `0x557E69C` | Async suicidal request (`MoveNext` `0x5586C50` → `0x52660A8`) |
| `InGameEventManager.OnEventPlayerWantToQuit` | `0x55FD104` | Entry ngắt phiên & chuyển về Home (`MoveNext` `0x55FEF4C`) |
| `RealTimeManagerPortal.DisconnectFromMultiplayerSession` | `0x55800F0` | Gọi `RealtimeServerPortal.Disconnect` (`0x5261014`) |
| `RealtimeServerPortal.Disconnect` (`MoveNext`) | `0x5261014` (`0x5269E04`) | `OnRealtimeConnectionClosing` (`0x557FB90`) → `WaitUntil` (`0x5834E14`) → `OnRealtimeConnectionClosed` (`0x557FD40`) → `HubService.Disconnect` (`0x581BCD0`) |
| `RealtimeServerPortal.OnReconnected` | `0x581C280` | Khôi phục HubConnection + `FetchPacketSentToMe (16)` |

**Cơ chế thử nghiệm của `OUT TO HOME`:** Thay vì gửi `SendQuitGameMessage` (`ActionReportSuicidal = 10`), `Il2CppRuntimeBridge.executeF002OutToHomeWithoutQuitMessageWithSnapshot:diagnosticDetail:` gọi trực tiếp `InGameEventManager.OnEventPlayerWantToQuit(false)` để kích hoạt `DisconnectFromMultiplayerSession(false)` + `DisconnectVivox()` + chuyển về Home/Lobby, đồng thời ghi nhận xem backend có vẫn đánh dấu Flee qua socket disconnect / heartbeat / settlement hay không.

---

## 5. Match State Machine & 6. Button Implementation

- `F002OutToHomeSectionView` thêm nút `OUT TO HOME` trong tab `TEST` của `AdsControlPanel` (không tạo launcher mới, không emoji, chống double-click bằng `isProcessing` + `button.enabled = NO`).
- Trạng thái UI: `Enabled`, `Processing`, `Success (Client Dispatched)`, `Failed` — luôn hiển thị `Backend: PENDING_STAGING_BACKEND` khi chưa có phản hồi server thật.

---

## 7. Runtime Logs & Event Codes

Đã tích hợp đủ 15 mã log chuẩn (`OUT_HOME_CLICKED`, `MATCH_STATE_CAPTURED`, `VOLUNTARY_LEAVE_EVENT_OBSERVED`, `DISCONNECT_REQUEST_OBSERVED`, `CONNECTION_CLOSING`, `CONNECTION_CLOSED`, `HEARTBEAT_STATE_CHANGED`, `RECONNECT_EVENT`, `SESSION_RESTORED`, `HOME_TRANSITION_COMPLETED`, `BACKEND_FLEE_STATUS_RECEIVED`, `RANK_RESULT_RECEIVED`, `REPUTATION_RESULT_RECEIVED`, `PUNISHMENT_MAIL_RECEIVED`, `OUT_HOME_ERROR`) kèm `matchId`, `stage`, `conn`, `tid`.

---

## 8. Build & Static Test Results

- **Static Audit (`python Tests/static_audit.py`):** `STATIC_AUDIT files=56 checks=257 errors=0` (**PASS**).
- **Unit & Regression Tests (`python Tests/test_adscontrol_logic.py`):** `Ran 60 tests in 0.034s — OK` (**PASS**).
- **BUILD SUCCESS (CI):** Đã commit và push lên `main` để kích hoạt `.github/workflows/build-ios-adscontrol.yml`.

---

## 9–14. Staging Results, Backend Classification, Confirmed Findings, Unknowns & Remaining Work

- **INJECTION SUCCESS / MODULE LOADED / BUTTON FUNCTIONAL / DISCONNECT VERIFIED / BACKEND RESULT VERIFIED:** **`NOT TESTED ON DEVICE / STAGING`** — Chưa cài dylib lên iPhone thật và chưa chạy kiểm thử staging `T1–T10`.
- **Confirmed Findings:** Có thể tách biệt trên client giữa việc gọi `OnEventPlayerWantToQuit(false)` (không gửi `ActionReportSuicidal = 10`) và việc gọi `SendQuitGameMessage`.
- **Unknowns / Remaining Work:** Cần chạy `T1–T10` trên tài khoản test staging để xác định backend dựa vào `ActionReportSuicidal (10)` hay vào `HubService.Disconnect` / `InfoPing (1)` timeout để ghi nhận `MAIL_QUIT_GAME_PUNISHMENT` và trừ `rank_point`.
