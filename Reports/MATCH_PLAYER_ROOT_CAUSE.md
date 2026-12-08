# Match Detection & Player Tracking Root Cause Validation

## 1. Root Cause of Previous Failures (`Match: None`, `Players: 0`)

Forensic comparison of `Il2CppRuntimeBridge.m` against `Làng Sói-5.40.1196.ipa` (`dump.cs` & `il2cpp.h`) confirmed three distinct root causes:

1. **Array vs `List<T>` Mismatch on `InGameDataAdmin.lsPlayerController`:**
   `InGameDataAdmin` (`TypeDefIndex 4293`) declares `public PlayerController[] lsPlayerController;` at offset `0x58`. Treating this `Il2CppArray*` (`struct PlayerController_array` in `il2cpp.h`) as a `List<PlayerController>` and reading `_size`/`_items` always yielded `0` elements.
2. **Unity `FindObjectOfType` / `FindObjectsOfType` Generic Overload Collision:**
   `UnityEngine.Object` (`TypeDefIndex 19084`) exposes 8 overloads including generic `FindObjectOfType<T>()` and `FindObjectsOfType<T>()`. Without filtering `!il2cpp_method_is_generic` and `param[0] == System.Type`, `il2cpp_class_get_method_from_name(..., 1)` risked selecting a generic or wrong overload.
3. **`TimeSystem.Stage` Enum Off-by-One:**
   `TimeSystem.Stage` (`TypeDefIndex 5990`) is 1-based (`Waiting = 1`, `RolePick = 2`, `Night = 3`, `EndNight = 4`, `Day = 5`, `Voting = 6`, `EndVoting = 7`, `End = 8`, `DelayResultVoting = 9`, `DelayResultEndgame = 10`), whereas the previous switch was 0-based (`Waiting = 0`).

## 2. Verified Match & Roster Resolution Chain

1. **Portal Resolution:** `RealTimeManagerPortal` (`TypeDefIndex 4023`, `MonoBehaviour`) via non-generic `FindObjectOfType(typeof(RealTimeManagerPortal))`, validated with `m_CachedPtr != NULL` (`UnityEngine.Object` `0x10`).
2. **`InGameDataAdmin` Resolution:** Reads `_inGameDataAdmin` (`0x190` on `RealTimeManagerPortal`), with fallback to `FindObjectOfType(typeof(InGameDataAdmin))` because `InGameDataAdmin : SingletonMono<InGameDataAdmin>` (`TypeDefIndex 4293`) is also a `MonoBehaviour`.
3. **Lifecycle & Teardown Guard:** Checks `isUnityObjectAlive:` (`m_CachedPtr != NULL`) and `InGameDataAdmin.isQuitting` (`0x159`). When `isQuitting == YES` or neither `InGameDataAdmin` nor active `PlayerController` instances exist, `captureLiveMatchSnapshot` returns `inMatch = NO`, `matchState = HiddenRoleMatchStateLobby`.
4. **Match ID & Stage:** Reads `InGameDataAdmin.matchingData` (`0x20`) -> `MatchingData.matchId` (`0x18`), falling back to `DataAdmin.currentMatchId` (`0x50`), and maps `InGameDataAdmin.gameStage` (`0x78`) via `TimeSystem.Stage` (`1..10`).
5. **Roster Array Traversal:** Reads `InGameDataAdmin.lsPlayerController` (`0x58`) as `Il2CppArray*` (`il2cpp_array_length` + `il2cpp_array_object_header_size` = `32` bytes), skipping `NULL` and destroyed (`m_CachedPtr == NULL`) slots, reading `isMine` (`0x50`), `get_isDead()` (`0x53C5534`), `SeatIndex` (`0x120`), and `playerData` (`0x30` -> `PlayerData` `id` `0x20`, `displayName` `0x28`, `roleCode` `0x38`, `isSilencerMuted` `0x54`).
