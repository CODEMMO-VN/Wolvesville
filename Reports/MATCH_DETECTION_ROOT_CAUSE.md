# MATCH DETECTION ROOT CAUSE
**Code Commit:** `7b52ad1` | **CI Run:** `48124337794` (`AdsControl-iOS-ARM64-Theos`, `272,553` bytes)

## 1. Root Cause
- Trước commit `7b52ad1`, `TestDataProvider.m` chỉ kiểm tra `WolvesvilleAuthorizedTestFeedURL` (HTTP URL = `nil`) nên luôn trả `matchId = nil` và `HiddenRoleMatchStateLobby` (`Match: None (Lobby)`), hoàn toàn không đọc runtime của `UnityFramework`.

## 2. Evidence from Original IPA (`global-metadata.dat`)
- `InGameDataAdmin` (`Type[4293]`): `MonoBehaviour` chỉ tồn tại trong scene trận đấu; chứa `matchingData` (`Type[1377] .MatchingData.matchId`) và `gameStage` (`TimeSystem.Stage`: `0=Waiting`, `1=RolePick`, `2/3=Night`, `4=Day`, `5/6=Voting`, `7+=End`).
- `DataAdmin` (`Type[1161]`): trường dự phòng `currentMatchId`.

## 3. Fix Implemented
- `Source/Il2CppRuntimeBridge.m` (`captureLiveMatchSnapshot`): dùng `UnityEngine.Object.FindObjectOfType(InGameDataAdmin)` trên main thread, đọc `matchingData.matchId`, `DataAdmin.currentMatchId`, và map `gameStage` sang `HiddenRoleMatchState`.
- `Source/HiddenRolesSectionView.m`: tự động refresh khi mở tab `TEST` hoặc bật `SHOW ALL PLAYER ROLES`, kèm `NSTimer` 2.5s (tự hủy khi đóng/tắt).

## 4. Tests & Remaining Limitations
- **Tests:** `test_il2cpp_bridge_match_and_roster_mapping` + 30/30 Python unit tests `OK`; `static_audit.py` `251` checks `0` errors; CI Build `48124337794` `PASS`.
- **Limitation:** Chưa chạy xác minh trên iPhone thật (`NOT TESTED`).
