# Runtime Bridge Forensic Audit (`Source/Il2CppRuntimeBridge.m`)

## 1. Exported IL2CPP C API Symbols (`UnityFramework`, `cryptid=0`)

All `22` `il2cpp_*` symbols dynamically resolved via `dlopen`/`dlsym` in `Il2CppRuntimeBridge.m` (`ensureResolved`) were verified present in `UnityFramework` (`241` total `il2cpp_*` symbols in `__LINKEDIT` string table):
- Core domain/class/field/method APIs (`il2cpp_domain_get`, `il2cpp_domain_get_assemblies`, `il2cpp_assembly_get_image`, `il2cpp_class_from_name`, `il2cpp_class_get_type`, `il2cpp_type_get_object`, `il2cpp_class_get_field_from_name`, `il2cpp_field_get_value`, `il2cpp_class_get_method_from_name`, `il2cpp_runtime_invoke`, `il2cpp_object_unbox`, `il2cpp_string_chars`, `il2cpp_string_length`, `il2cpp_array_length`, `il2cpp_array_object_header_size`, `il2cpp_object_get_class`).
- Method-signature inspection APIs (`il2cpp_class_get_methods`, `il2cpp_method_get_name`, `il2cpp_method_get_param_count`, `il2cpp_method_get_param`, `il2cpp_method_is_generic`, `il2cpp_class_from_type`).

## 2. Inventory of All Runtime Lookups in `Source/Il2CppRuntimeBridge.m`

| Class (`Namespace`, `TypeDefIndex`) | Member | Expected Signature / Type | Verified Binary RVA / Offset | Status |
|---|---|---|---|---|
| `UnityEngine.Object` (`UnityEngine`, `19084`) | `m_CachedPtr` | `IntPtr` (`intptr_t`) | Field `0x10` | **VERIFIED** |
| `UnityEngine.Object` (`UnityEngine`, `19084`) | `FindObjectOfType(Type)` | `static Object FindObjectOfType(Type)` | RVA `0x6A8B21C` (`!is_generic && argc==1 && arg0==System.Type`) | **VERIFIED** |
| `UnityEngine.Object` (`UnityEngine`, `19084`) | `FindObjectsOfType(Type)` | `static Object[] FindObjectsOfType(Type)` | RVA `0x6A8A808` (`!is_generic && argc==1 && arg0==System.Type`) | **VERIFIED** |
| `RealTimeManagerPortal` (`""`, `4023`) | `_inGameDataAdmin` | `InGameDataAdmin` | Field `0x190` | **VERIFIED** |
| `InGameDataAdmin` (`""`, `4293`) | `matchingData` | `MatchingData` | Field `0x20` | **VERIFIED** |
| `InGameDataAdmin` (`""`, `4293`) | `lsPlayerController` | `PlayerController[]` (`Il2CppArray*`) | Field `0x58` (header `32` bytes per `il2cpp.h` `PlayerController_array`) | **VERIFIED & FIXED** |
| `InGameDataAdmin` (`""`, `4293`) | `gameStage` | `TimeSystem.Stage` (`int32`) | Field `0x78` (`1..10`) | **VERIFIED & FIXED** |
| `InGameDataAdmin` (`""`, `4293`) | `channelVoiceJoined` | `TimeSystem.Type` (`int32`) | Field `0x104` | **VERIFIED** |
| `InGameDataAdmin` (`""`, `4293`) | `isQuitting` | `bool` | Field `0x159` | **VERIFIED (ADDED GUARD)** |
| `MatchingData` (`""`, `1377`) | `matchId` | `string` | Field `0x18` | **VERIFIED** |
| `DataAdmin` (`""`, `1161`) | `currentMatchId` | `string` | Field `0x50` | **VERIFIED** |
| `DataAdmin` (`""`, `1161`) | `IsAllowShowInterstitialAds()` | `bool ()` (0 args) | RVA `0x59D78E0` | **VERIFIED** |
| `PlayerController` (`""`, `2741`) | `playerData` | `PlayerData` | Field `0x30` | **VERIFIED** |
| `PlayerController` (`""`, `2741`) | `isMine` | `bool` | Field `0x50` | **VERIFIED** |
| `PlayerController` (`""`, `2741`) | `SeatIndex` | `int` (`int32`) | Field `0x120` | **VERIFIED** |
| `PlayerController` (`""`, `2741`) | `get_isDead()` | `bool ()` (0 args) | RVA `0x53C5534` | **VERIFIED** |
| `PlayerData` (`""`, `2742`) | `id` | `string` | Field `0x20` | **VERIFIED** |
| `PlayerData` (`""`, `2742`) | `displayName` | `string` | Field `0x28` | **VERIFIED** |
| `PlayerData` (`""`, `2742`) | `roleCode` | `GameRole.RoleCode` (`int32`) | Field `0x38` | **VERIFIED** |
| `PlayerData` (`""`, `2742`) | `isSilencerMuted` | `bool` | Field `0x54` | **VERIFIED** |
| `Helios.Ads.AdsManager` (`Helios.Ads`, `7679`) | `IsAdsAvailable(AdType)` | `bool (AdType)` (1 arg) | RVA `0x59BA8D4` (`BANNER=0`, `REWARD_VIDEO=1`, `INTERSTITIAL=2`) | **VERIFIED & FIXED** |

## 3. Summary of Fixes Applied & Verified

1. **Overload Disambiguation:** `findNonGenericUnityFindMethod:onObjectClass:` avoids generic `T FindObjectOfType<T>()` / `T[] FindObjectsOfType<T>()` overloads.
2. **Array Layout (`PlayerController[]`):** Verified `struct PlayerController_array` in `dump/tool_based_il2cpp/il2cpp.h` (`Il2CppObject` + `bounds` + `max_length` = `32` bytes header). Bridge checks for `_items` first and treats `lsPlayerController` directly as `Il2CppArray*` when `_items` is absent.
3. **`IsAdsAvailable(AdType)` Invocation:** Added `invokeBoolMethod:onObject:ofClass:withInt32Arg:fallback:` passing `&adType` (`1` = `REWARD_VIDEO`, `2` = `INTERSTITIAL`).
4. **`TimeSystem.Stage` Mapping & Teardown:** Aligned `mapGameStage:` to `TimeSystem.Stage` (`1..10`), added `InGameDataAdmin` direct fallback lookup (`SingletonMono<InGameDataAdmin>`), and added `isQuitting` (`0x159`) teardown guard.
