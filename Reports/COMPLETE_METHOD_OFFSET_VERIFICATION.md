# COMPLETE METHOD OFFSET VERIFICATION MATRIX

Verified against `dump/il2cpp_methods.csv`, `dump/tool_based_il2cpp/script.json`, and `UnityFramework` ARM64 (`5.40.1196`).

| Class | Method | Token / Idx | RVA | Params / Generic | ARM64 Prologue | Source Usage | Status |
|---|---|---|---|---|---|---|---|
| `InGameChatLogController` | `Reload` | `0x060043f1` / `17392` | `0x55EC0E0` | `0` / `False` | `stp x20, x19, [sp, #-0x20]!` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `InGameChatLogController` | `SwitchChannelOnServerRequest` | `0x060043ce` / `17357` | `0x55E9DC8` | `1` / `False` | `sub sp, sp, #0x60` | Recon / Active Lock | `VERIFIED_BINARY` |
| `InGameChatLogController` | `OnReceivedChatMessage` | `0x060043cf` / `17358` | `0x55EA294` | `1` / `False` | `stp x24, x23, [sp, #-0x40]!` | Recon | `VERIFIED_BINARY` |
| `RealTimeManagerPortal` | `SendThrowItem` | `0x06003e25` / `15908` | `0x557EA50` | `4` / `False` | `stp x26, x25, [sp, #-0x50]!` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `RealTimeManagerPortal` | `ResponseThrowStuff` | `0x06003e16` / `15893` | `0x557E104` | `1` / `False` | `stp x24, x23, [sp, #-0x40]!` | Recon | `VERIFIED_BINARY` |
| `GameMiscController` | `OnShowItemThrow` | `0x06004154` / `16723` | `0x55BB100` | `4` / `False` | `sub sp, sp, #0xa0` | Recon | `VERIFIED_BINARY` |
| `ThrowItemsModel` | `UseWeapon` | `0x0600580d` / `22540` | `0x575FCAC` | `3` / `False` | `sub sp, sp, #0x90` | Recon | `VERIFIED_BINARY` |
| `PlayerController` | `ShowRevealRoleUI` | `0x06002a36` / `10805` | `0x53CCC68` | `0` / `False` | `sub sp, sp, #0x50` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `PlayerController` | `get_isDead` | `0x060029e4` / `10723` | `0x53C5534` | `0` / `False` | `ldrb w0, [x0, #0x385] \| ret` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `AssetsManager` | `GetIcon` | `0x0600005b` / `90` | `0x51ADD34` | `1` / `False` | `sub sp, sp, #0x40` | Called by `ShowRevealRoleUI` | `VERIFIED_BINARY` |
| `UnityEngine.GameObject` | `SetActive` | `0x06000ec7` / `119174` | `0x6A80ED0` | `1` / `False` | `stp x22, x21, [sp, #-0x30]!` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `UnityEngine.GameObject` | `get_activeSelf` | `0x06000ec8` / `119175` | `0x6A80FE8` | `0` / `False` | `stp x20, x19, [sp, #-0x20]!` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `UnityEngine.UI.Image` | `set_sprite` | `0x06000142` / `162440` | `0x6B97AB8` | `1` / `False` | `stp d9, d8, [sp, #-0x50]!` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `UnityEngine.UI.Image` | `get_sprite` | `0x06000141` / `162439` | `0x6BA71D4` | `0` / `False` | `ldr x0, [x0, #0xd8] \| ret` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `UnityEngine.Object` | `FindObjectOfType(Type)` | `0x06000fe3` / `119458` | `0x6A8B4C4` | `1` / `False` | `stp x22, x21, [sp, #-0x30]!` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `UnityEngine.Object` | `FindObjectsOfType(Type)` | `0x06000fcc` / `119435` | `0x6A8A8BC` | `1` / `False` | `stp x22, x21, [sp, #-0x30]!` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
