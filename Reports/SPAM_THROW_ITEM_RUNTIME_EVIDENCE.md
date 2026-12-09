# Spam Throw Item — Runtime & Binary Evidence

- **Source Files:** `Source/MiscModels.h/.m`, `Source/MiscSettings.h/.m`, `Source/MiscThrowItemController.h/.m`, `Source/MiscManager.h/.m`, `Source/MiscSectionView.m`, `Source/Il2CppRuntimeBridge.m`.
- **Verified Call Graph (`VERIFIED_BINARY`):**
  - `InGameDataAdmin.itemThrow` (`0x118`, `ItemThrow` `TypeDefIndex 5434`: `item_id` `0x10`, `tem_name` `0x18`, `quantity` `0x20`, `owned` `0x40`)
  - `InGameDataAdmin.playerControllerMine` (`0x50`) -> `PlayerController.SeatIndex` (`0x120`)
  - `RealTimeManagerPortal.SendThrowItem(int, int, string, int)` (`TypeDefIndex 4023`, `0x06003e25`, MethodDef `15908`, RVA `0x557EA50`)
  - `RealTimeManagerPortal.ResponseThrowStuff(ThrowItemData)` (`0x06003e16`, RVA `0x557E104`) -> `OnReceivedThrowItemPacket` (`0x30`) -> `GameMiscController.OnShowItemThrow` (`0x55BB100`)
- **Fixes Applied (`FIXED_AND_RETESTED`):** Added `SIGNATURE_MISMATCH` validation on `SendThrowItem(4)`, `il2cpp_string_new` check, `1.0s` cooldown + `owned > 0` enforcement, and clarified `EXECUTION_CONFIRMED (Client Dispatch)` vs server `ResponseThrowStuff`.
- **Authorized Live Match Request-Response (`BLOCKED`):** Requires physical iPhone in an active match.
