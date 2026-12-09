# Spam Throw Item — Forensic Audit (`5.40.1196`)

- **Commit:** `02ee0e03bc357a44bdca6a3b65daf01ad3199f55` | **UnityFramework UUID:** `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`
- **Verified Targets:** `RealTimeManagerPortal.SendThrowItem` (`0x06003e25`, `0x557EA50`), `ResponseThrowStuff` (`0x06003e16`, `0x557E104`), `ThrowItemsModel.UseWeapon` (`0x0600580d`, `0x575FCAC`), `GameMiscController.OnShowItemThrow` (`0x55BB100`), `InGameDataAdmin.itemThrow` (`0x118`), `ItemThrow` (`0x10`, `0x18`, `0x20`, `0x40`).
- **Source & Safety (`VERIFIED_STATIC`):** `MiscThrowItemController.m` + `Il2CppRuntimeBridge.m:832-999` validate `MODULE_DISABLED`..`UNKNOWN_FAILURE`, `1.0s` client cooldown, `owned > 0`, `SeatIndex` roster presence, and `SendThrowItem(4)` non-generic signature. Client dispatch is explicitly distinguished from server `ResponseThrowStuff` acceptance (`PHYSICAL_DEVICE_VERIFICATION = BLOCKED`).
