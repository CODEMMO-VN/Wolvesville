# SPAM THROW ITEM FORENSIC AUDIT (`ITEM_NOT_AVAILABLE` ROOT CAUSE REPAIR)

- **Code Commit:** `269b8c4412ccd560ea117610d6a05a94273b74cf`
- **CI Run / Artifact:** `48270542810` (`completed` / `success`) | `AdsControl-iOS-ARM64-Theos` (`16267071878`, `363552` bytes)

## 1. Root Cause of `ITEM_NOT_AVAILABLE` on Runtime
1. **`InGameDataAdmin.itemThrow` (`+0x118`) is `NULL` until manual tap:** In `Làng Sói 5.40.1196`, `InGameDataAdmin.itemThrow` is only populated after the player opens `ThrowItemsViewController` and calls `TapItem(ItemThrow)`. Entering a match and turning Spam Throw Item ON without manually tapping an item caused `Il2CppRuntimeBridge.inspectOrExecuteThrowItemWithEnabled:` to read `itemThrow == NULL` and immediately return `ITEM_NOT_AVAILABLE`, skipping `ThrowItemsModel.listThrowItems` (`+0x20`).
2. **No controlled auto-throw timer when toggled ON:** `MiscThrowItemController.applyEnabled:YES` previously ran `executeAuthorizedThrow:NO` (validate only) and never executed `SendThrowItem` automatically unless `Validate & Throw (1x)` was tapped manually.

## 2. Repairs Implemented
1. **`ThrowItemsModel.listThrowItems` Inventory Fallback (`Source/Il2CppRuntimeBridge.m`):**
   - When `InGameDataAdmin.itemThrow` is `NULL` or has `MAX(owned, quantity) <= 0`, resolves active `ThrowItemsModel` (`TypeDefIndex: 5444`), iterates `listThrowItems` (`_items`, `_size`), skips `isGift == YES`, and selects the first owned/available `ItemThrow` (`item_id.length > 0 && MAX(owned, quantity) > 0`).
   - Differentiates `NO_OWNED_ITEMS` (empty `listThrowItems`), no owned/quantity > 0 item, and `ThrowItemsModel unavailable`.
2. **Bounded Auto-Throw Timer (`Source/MiscThrowItemController.m`):**
   - Added `autoThrowTimer` (`1.5s` interval, respecting `>= 1.0s` client cooldown and server validation), invalidating cleanly on `applyEnabled:NO`, `stopForReason:`, `ThrowItemDiagInvalidMatchState`, and `dealloc`.
   - Continues to distinguish `CLIENT_DISPATCHED` (`SendThrowItem` `0x557EA50` invoked) from `ResponseThrowStuff` (`0x557E104`) / `OnShowItemThrow` (`0x55BB100`).

## 3. Verification
- `TestThreeModuleForensicRepair.test_spam_throw_item_list_throw_items_fallback_and_auto_throw_timer`: `UNIT_TEST_PASS`
- `ARM64_BUILD_PASS`: Run `48270542810` / Artifact `16267071878`
- `DEVICE_RUNTIME_PASS`: `UNVERIFIED` (requires physical iPhone)
