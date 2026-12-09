# IL2CPP Offset Verification — Throw Item & Shared Runtime

## 1. Verified Methods (Distinct Tokens, MethodDef Indices, and ARM64 RVAs)

| Class (`TypeDefIndex`) | Method & Signature | MethodDef | Token | Native RVA | Binary Prologue (`UnityFramework`) | Runtime Validated |
|---|---|---:|---|---|---|---|
| `RealTimeManagerPortal` (`4023`) | `void SendThrowItem(int, int, string, int)` | `15908` | `0x06003e25` | `0x557EA50` | `fa67bba9 f85f01a9 f65702a9 f44f03a9` | Dynamic `il2cpp_class_get_method_from_name(..., 4)` (Device `NOT TESTED`) |
| `RealTimeManagerPortal` (`4023`) | `void ResponseThrowStuff(ThrowItemData)` | `15893` | `0x06003e16` | `0x557E104` | `f85fbca9 f65701a9 f44f02a9 fd7b03a9` | Metadata + binary verified |
| `ThrowItemsModel` (`5444`) | `UniTask UseWeapon(string, string, string)` | `22540` | `0x0600580d` | `0x575FCAC` | `ff4302d1 f85f05a9 f65706a9 f44f07a9` | Metadata + binary verified |
| `ThrowItemsModel` (`5444`) | `void GetThrowItemsList(Action, Action)` | `22534` | `0x06005807` | `0x575F20C` | `ff4302d1 fa6704a9 f85f05a9 f65706a9` | Metadata + binary verified |
| `GameMiscController` (`4165`) | `void OnShowItemThrow(int, int, string, int)` | — | — | `0x55BB100` | `ff8302d1 fa6705a9 f85f06a9 f65707a9` | Metadata + binary verified |
| `ItemThrow` (`5434`) | `int get_purchaseCost()` | — | — | `0x575DF5C` | `082440b9 095040b9 207d081b c0035fd6` | `price * purchaseQuantity` verified |

## 2. Verified Instance Fields (`il2cpp.h` & `dump.cs`)

| Declaring Class (`TypeDefIndex`) | Field | Type | Offset | Verification |
|---|---|---|---:|---|
| `InGameDataAdmin` (`4293`) | `playerControllerMine` | `PlayerController` | `0x50` | Verified in `dump.cs` |
| `InGameDataAdmin` (`4293`) | `lsPlayerController` | `PlayerController[]` (`Il2CppArray*`, header `32` bytes) | `0x58` | Verified in `dump.cs` + `il2cpp.h` |
| `InGameDataAdmin` (`4293`) | `gameStage` | `TimeSystem.Stage` (`int32`) | `0x78` | Verified in `dump.cs` |
| `InGameDataAdmin` (`4293`) | `itemThrow` | `ItemThrow` | `0x118` | Verified in `dump.cs` |
| `InGameDataAdmin` (`4293`) | `isQuitting` | `bool` | `0x159` | Verified in `dump.cs` |
| `PlayerController` (`2741`) | `SeatIndex` | `int32` | `0x120` | Verified in `dump.cs` |
| `ItemThrow` (`5434`) | `item_id` | `string` | `0x10` | Verified in `dump.cs` + `il2cpp.h` |
| `ItemThrow` (`5434`) | `tem_name` | `string` | `0x18` | Verified in `dump.cs` + `il2cpp.h` |
| `ItemThrow` (`5434`) | `quantity` | `int32` | `0x20` | Verified in `dump.cs` + `il2cpp.h` |
| `ItemThrow` (`5434`) | `owned` | `int32` | `0x40` | Verified in `dump.cs` + `il2cpp.h` |
| `ThrowItemData` (`5981`) | `seatIdxFrom`, `seatIdxTo`, `itemId`, `quantity` | `int32`, `int32`, `string`, `int32` | `0x10`, `0x14`, `0x18`, `0x20` | Verified in `dump.cs` |

## 3. ASLR & Runtime Resolution Safety

`Il2CppRuntimeBridge.m` does **not** hardcode static RVAs; it resolves all classes, fields, and `SendThrowItem` (`argsCount = 4`) dynamically through `UnityFramework`'s exported `il2cpp_*` C API (`il2cpp_class_from_name`, `il2cpp_class_get_field_from_name`, `il2cpp_class_get_method_from_name`, `il2cpp_field_get_value`, `il2cpp_string_new`, `il2cpp_runtime_invoke`), avoiding ASLR slide drift.
