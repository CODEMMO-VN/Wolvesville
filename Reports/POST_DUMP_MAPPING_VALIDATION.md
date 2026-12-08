# Post-Dump Mapping Validation (`904 / 904` Anomaly & Metadata v31 Audit)

## 1. Root Cause of the `904 / 904` Anomaly

Forensic inspection of `Tools/extract_il2cpp_mappings.py` (prior to this fix), `dump/il2cpp_method_mappings.csv`, and `dump/il2cpp_unresolved.csv` proved that:

1. **100% Overlap (Not Complementary):** Both CSVs iterated over the exact same `904` `MethodDefinition` entries across the `13` `TARGET_CLASSES`. For every row, `il2cpp_method_mappings.csv` wrote `UNRESOLVED_STATIC_CODE_REGISTRATION` and `il2cpp_unresolved.csv` simultaneously appended the same method.
2. **Metadata v31 Struct Alignment Bug (`32` vs `36` bytes):**
   In `global-metadata.dat` v31 (`0xFAB11BAF`), `Il2CppMethodDefinition` is **36 bytes** (`METHODS_SIZE = 6,952,284 / 36 = 193,119`), because v31 includes `returnParameterToken` (`int32`) at `+0x0C` before `parameterStart` (`+0x10`), `genericContainerIndex` (`+0x14`), `token` (`+0x18`), `flags` (`+0x1C`), `iflags` (`+0x1E`), `slot` (`+0x20`), and `parameterCount` (`+0x22`).
   - The previous unpack `<iiiiiIHHHH` read `genericContainerIndex` (`-1` = `0xFFFFFFFF`) as `metadata_token` (producing `0xffffffff` for most non-generic methods and colliding `15` overloaded method names into `885` tuples instead of `904` unique tokens).
   - It read `parameterStart` as `genericContainerIndex`, falsely marking parameterized methods as `is_generic = True`.
3. **No Binary Registration Parsing:** The standalone script did not parse `CodeRegistration` (`0x88E0218`) / `MetadataRegistration` (`0x8B89D48`) or cross-reference `Perfare/Il2CppDumper v6.7.46` (`dump/tool_based_il2cpp/dump.cs` and `script.json`).

## 2. Reclassified Coverage Breakdown (Denominator = `904` Target `MethodDefinition`s)

Cross-referencing all `904` unique `(TypeDefIndex, MethodToken)` entries from `global-metadata.dat` v31 against `dump/tool_based_il2cpp/dump.cs` and `script.json`:

| Category | Count | % of `904` | Definition & Evidence |
|---|---:|---:|---|
| `RESOLVED` | `843` | `93.25%` | Concrete native RVA in `UnityFramework` (`__TEXT.__text` / `__TEXT.il2cpp`), including `100%` of all game-class methods (`DataAdmin` 44, `AdsManager` 24, `HomeController` 330, `InGameDataAdmin` 22, `MatchingData` 1, `PlayerController` 278, `PlayerData` 4, `RealTimeManagerPortal` 83, `WerewolfLinkedRevealData` 1) + `56` `UnityEngine.Object` methods. |
| `EXTERNAL` | `27` | `2.99%` | `UnityEngine.Object` `[FreeFunction]` / `InternalCall` (`iflags & 0x1000`) engine C++ bindings (`RVA: -1`). |
| `GENERIC_SHARED` | `17` | `1.88%` | `UnityEngine.Object` generic method definitions (`mgen >= 0`) with concrete instantiations in `script.json`. |
| `NO_NATIVE_BODY` | `17` | `1.88%` | `UnityEngine.Object` open generic method definitions (`mgen >= 0`) without concrete AOT instantiation in `script.json`. |
| `UNRESOLVED` | `0` | `0.00%` | Zero concrete managed methods lack native RVAs. |
| `ABSTRACT` | `0` | `0.00%` | Zero abstract/interface methods in the `13` target classes. |
| `AMBIGUOUS` | `0` | `0.00%` | All `904` `(TypeDefIndex, MethodToken)` pairs are unique; overload disambiguation is handled at runtime by `findNonGenericUnityFindMethod:onObjectClass:`. |
| `NOT_APPLICABLE` | `0` | `0.00%` | — |
| **Total** | **`904`** | **`100.00%`** | `843 / (843 + 17) = 98.02%` of non-external, instantiable managed methods resolved directly by RVA. |

## 3. Reproducible Extractor Fix & Re-Run

`Tools/extract_il2cpp_mappings.py` was updated to unpack `<iiiiiiIHHHH` (v31 36-byte layout) and cross-reference `dump/tool_based_il2cpp/{dump.cs,script.json}`. Re-running produced:
- `EXTRACTED meta_magic=0xfab11baf meta_ver=31 uf_uuid=C7D3AED6-EC35-31EC-B0A9-D8678A884E79 cryptid=0 types=28646 fields=116557 methods=193119 target_mappings=904 unresolved=0`
- All `904` rows in `dump/il2cpp_method_mappings.csv` now carry unique `0x06xxxxxx` tokens and `0` rows remain in `dump/il2cpp_unresolved.csv`.
