# PLAYER TRACKING ROOT CAUSE
**Code Commit:** `7b52ad1` | **CI Run:** `48124337794`

## 1. Root Cause
- `PlayerRoleRepository` luôn có `0` phần tử vì `TestDataProvider.m` trả mảng rỗng `@[]` khi không có HTTP test feed URL, chưa bao giờ đọc danh sách `PlayerController` đang sống trong `UnityFramework`.

## 2. Evidence from Original IPA (`global-metadata.dat`)
- `InGameDataAdmin` (`Type[4293]`): chứa `lsPlayerController` (`System.Collections.Generic.List<PlayerController>`, có `_items` và `_size`) và `playerControllerMine`.
- `PlayerController` (`Type[2741]`): chứa `isMine`, `SeatIndex`, `get_isDead()`, `playerData` (`Type[2742] .PlayerData`: `id`, `displayName`, `roleCode`, `gangNow`, `isSilencerMuted`).

## 3. Fix Implemented
- `Source/Il2CppRuntimeBridge.m`: duyệt `lsPlayerController._items[0.._size-1]`, kiểm tra `m_CachedPtr != NULL`, đọc `id`, `displayName`, `SeatIndex`, `isMine`, `get_isDead()`, rồi đồng bộ qua `PlayerRoleRepository.replaceRecords:forMatchId:` (tự xử lý join/leave và chống trùng lặp).

## 4. Tests & Remaining Limitations
- **Tests:** `test_il2cpp_bridge_match_and_roster_mapping`, `test_player_leave_and_application_restart_isolation`, `test_duplicate_player_and_duplicate_update_dedup` (`PASS`).
- **Limitation:** Chưa test trực tiếp trên iPhone vật lý (`NOT TESTED`).
