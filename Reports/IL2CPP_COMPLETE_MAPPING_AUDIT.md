# IL2CPP Complete Mapping Audit (`Source/Il2CppRuntimeBridge.m`)

## 1. Executive Summary

Cross-checking `Source/Il2CppRuntimeBridge.m` against the `Perfare/Il2CppDumper v6.7.46` extraction of `Làng Sói-5.40.1196.ipa` (`UnityFramework` SHA-256 `550d98de45619c72888a167a4ef3ccdfafb03eac79e9942372cb7adeff62e9b9`, `global-metadata.dat` SHA-256 `e6afa254b83ee61d5dfd264a26afb28f330fff58297cfa710563339b8e5759ee`, Metadata v31) identified **4 concrete runtime lookup/mapping bugs** in `Il2CppRuntimeBridge.m`, all of which have now been fixed:

1. **Overload Resolution on `UnityEngine.Object.FindObjectOfType` / `FindObjectsOfType`:**
   `UnityEngine.Object` (`TypeDefIndex 19084`) has 8 overloads including generic `T FindObjectOfType<T>()` and `T[] FindObjectsOfType<T>()`. Calling `il2cpp_class_get_method_from_name(..., 1)` could match a generic or wrong overload.
   - **Fix:** `findNonGenericUnityFindMethod:onObjectClass:` enumerates methods with `il2cpp_class_get_methods`, rejecting `il2cpp_method_is_generic` and verifying `param_count == 1` with `param[0] == System.Type`.
2. **`InGameDataAdmin.lsPlayerController` Type Mismatch (`PlayerController[]` vs `List<PlayerController>`):**
   `dump.cs` (`TypeDefIndex 4293`, offset `0x58`) shows `public PlayerController[] lsPlayerController;` — a raw `Il2CppArray*`, **not** a `System.Collections.Generic.List<T>`. The previous code read `_size` and `_items` from it, always yielding `listSize = 0` and `itemsArray = NULL`.
   - **Fix:** Check for `_items` field first; when absent, treat `lsPlayerController` directly as `(Il2CppArray *)listObj` and read `il2cpp_array_length(itemsArray)`.
3. **`Helios.Ads.AdsManager.IsAdsAvailable(AdType)` Argument Count Mismatch:**
   `dump.cs` (`TypeDefIndex 7679`, RVA `0x59BA8D4`) defines `public bool IsAdsAvailable(AdType adType)` with **1 parameter** (`AdType`: `BANNER=0`, `REWARD_VIDEO=1`, `INTERSTITIAL=2`). The previous code called `il2cpp_class_get_method_from_name(adsMgrClass, "IsAdsAvailable", 0)`, which always returned `NULL`.
   - **Fix:** Added `invokeBoolMethod:onObject:ofClass:withInt32Arg:fallback:` using `argsCount = 1` and passing `&adType` for `REWARD_VIDEO (1)` and `INTERSTITIAL (2)`.
4. **`TimeSystem.Stage` Enum Off-by-One in `mapGameStage:`:**
   `dump.cs` (`TypeDefIndex 5990`) defines `Waiting = 1`, `RolePick = 2`, `Night = 3`, `EndNight = 4`, `Day = 5`, `Voting = 6`, `EndVoting = 7`, `End = 8`, `DelayResultVoting = 9`, `DelayResultEndgame = 10`. The previous `switch` was 0-based (`Waiting = 0`, etc.), shifting every match stage by 1.
   - **Fix:** Updated `mapGameStage:` and the `fallback` stage value (`5` for `Day`) to match `TimeSystem.Stage` (`TypeDefIndex 5990`) exactly.

## 2. Symbol & API Resolution Verification

All 22 dynamically resolved `il2cpp_*` C API functions in `Il2CppRuntimeBridge.m` (`dlopen`/`dlsym` against `UnityFramework`) were verified present in `UnityFramework`'s symbol table (`241` total `il2cpp_*` symbols):
- `il2cpp_domain_get`, `il2cpp_domain_get_assemblies`, `il2cpp_assembly_get_image`, `il2cpp_class_from_name`
- `il2cpp_class_get_type`, `il2cpp_type_get_object`, `il2cpp_class_get_field_from_name`, `il2cpp_field_get_value`
- `il2cpp_class_get_method_from_name`, `il2cpp_runtime_invoke`, `il2cpp_object_unbox`
- `il2cpp_string_chars`, `il2cpp_string_length`, `il2cpp_array_length`, `il2cpp_array_object_header_size`, `il2cpp_object_get_class`
- `il2cpp_class_get_methods`, `il2cpp_method_get_name`, `il2cpp_method_get_param_count`, `il2cpp_method_get_param`, `il2cpp_method_is_generic`, `il2cpp_class_from_type`

## 3. Remaining Runtime Verification Scope

- Static audit, unit tests, and ARM64 compilation verify structural correctness and exact schema alignment with IPA `5.40.1196`.
- Live on-device execution on a physical iPhone (`NOT TESTED` in this environment) is required to observe runtime `Il2CppLiveMatchSnapshot` and `Il2CppLiveAdsSnapshot` values inside an active match.
