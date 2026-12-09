# SPAM THROW ITEM FUNCTIONAL AUDIT REPORT

**Note:** Disabled state (`MODULE_DISABLED`) when toggle is `OFF` is expected behavior, not a defect.

## 1. Verified Binary & Source Chain
1. **Toggle & Cooldown Gate:** `MiscSectionView` → `MiscManager` → `MiscThrowItemController.runDiagnosticWithTargetSeat:executeAuthorizedThrow:` (clamps `targetSeatIdx` to `1..16`, enforces `>= 1.0s` client cooldown).
2. **Runtime Inspection & Dispatch (`Il2CppRuntimeBridge.inspectOrExecuteThrowItemWithEnabled:`):**
   - Verifies `RealTimeManagerPortal` & `InGameDataAdmin` alive, `!isQuitting`, `gameStage > 0 && stage != 8 && stage != 10`.
   - Reads `playerControllerMine.SeatIndex` (`localSeat > 0`).
   - Reads `InGameDataAdmin.itemThrow` (`0x118`) → `ItemThrow.item_id` (`0x10`), `tem_name` (`0x18`), `quantity` (`0x20`), `owned` (`0x40`); rejects if `item_id` empty or `MAX(owned, quantity) <= 0`.
   - Validates `targetSeatIdx` exists in live `InGameDataAdmin.lsPlayerController[]` (`0x58`).
   - Invokes non-generic 4-arg `RealTimeManagerPortal.SendThrowItem(seatIdxFrom, seatIdxTo, itemId, 1)` (`RVA 0x557EA50`, `tok 0x06003e25`).

## 2. Status
- **Source / Binary / Unit Tests:** `VERIFIED_SOURCE` / `VERIFIED_BINARY` / `VERIFIED_TEST`.
- **Live Server `ResponseThrowStuff` Round-Trip:** `BLOCKED` (requires physical iPhone test in an authorized match with an owned throwable item and toggle `ON`).
