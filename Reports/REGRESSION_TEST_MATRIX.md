# Regression Test Matrix

| Category | Test / Check | Expected | Actual | Evidence | Status |
|---|---|---|---|---|---|
| Static Analysis | `Tests/static_audit.py` | `0` errors across all `Source/` files | `STATIC_AUDIT files=56 checks=248 errors=0` | `Tests/static_audit.py` | **VERIFIED_STATIC** |
| Metadata Validation | `Tools/extract_il2cpp_mappings.py` | v31, `904` unique tokens, `0` unresolved | `types=28646 fields=116557 methods=193119 target_mappings=904 unresolved=0` | `dump/*.csv` | **VERIFIED_BINARY** |
| Binary Analysis | `Il2CppDumper v6.7.46` + ARM64 prologues | Valid `CodeRegistration` & `__TEXT.il2cpp` RVAs | `CodeRegistration=0x88E0218`, all target RVAs verified | `dump/tool_based_il2cpp/il2cppdumper.log` | **VERIFIED_BINARY** |
| Unit & Logic Tests | `Tests/test_adscontrol_logic.py` (37 tests) | All 37 tests pass | `Ran 37 tests OK` | `Tests/test_adscontrol_logic.py` | **VERIFIED_STATIC** |
| Integration / Bridge Contract | `test_shared_bridge_states_and_non_latching_init`, `test_20_point_regression_*`, `test_throw_item_*` | Non-latching init, 10 bridge states, 11 throw diag codes, dead-player guard | All pass | `Tests/test_adscontrol_logic.py` | **VERIFIED_STATIC** |
| Physical Device | Live iPhone runtime & screenshots | On-device logs & screenshots | No device connected | — | **BLOCKED** |
