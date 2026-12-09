# Ten Independent Verification Passes (`02ee0e03bc357a44bdca6a3b65daf01ad3199f55`)

| Pass | Scope | Tool / Command | Result |
|---|---|---|---|
| 1. IPA & Mach-O Integrity | `LngSi`, `UnityFramework`, `Info.plist` | `extreme_forensic_audit.py` | **VERIFIED_BINARY** (`cryptid=0`, ARM64, UUIDs matched) |
| 2. Metadata Version & Tables | `global-metadata.dat` v31 | `Tools/extract_il2cpp_mappings.py` | **VERIFIED_BINARY** (`28,646` types, `116,557` fields, `193,119` methods) |
| 3. Metadata-to-Native Registration | `CodeRegistration` / `MetadataRegistration` | `Perfare/Il2CppDumper v6.7.46` | **VERIFIED_BINARY** (`0x88E0218` / `0x8B89D48`, ExitCode `0`) |
| 4. Method RVA & Signatures | 16 target methods across 3 modules | `extreme_forensic_audit.py` | **VERIFIED_BINARY** (all 16 tokens, RVAs & ARM64 prologues matched) |
| 5. Field Offsets & Object Layout | 28 target fields across 3 modules | `extreme_forensic_audit.py` + `il2cpp.h` | **VERIFIED_BINARY** (all 28 offsets & `PlayerController_array` `32`-byte hdr matched) |
| 6. Shared Runtime Bridge & Init | `ensureResolved` & 10 `Il2CppBridgeState`s | `Il2CppRuntimeBridge.m` + `test_shared_bridge_states_and_non_latching_init` | **VERIFIED_STATIC** |
| 7. Show All Player Roles Integration | Toggle-only TEST tab + `PlayerCardRoleRenderer` | `Tests/test_adscontrol_logic.py` | **VERIFIED_STATIC** (`10`-player fixture, death & multi-match timer) |
| 8. Spam Throw Item Integration | `SendThrowItem(4)` + 11 diag codes + cleanup | `Tests/test_adscontrol_logic.py` | **VERIFIED_STATIC** (`0` Voice/IdxTo dangling refs) |
| 9. Ads Control Diagnostics | `IsAllowShowInterstitialAds`, `IsAdsAvailable`, `AdLoadLifecycle` | `Tests/test_adscontrol_logic.py` | **VERIFIED_STATIC** |
| 10. Regression & ARM64 Artifact | `static_audit.py` (`248` checks), `test_adscontrol_logic.py` (`37` tests), CI | `Tests/static_audit.py` + GitHub Actions | **VERIFIED_STATIC** (Device: `PHYSICAL_DEVICE_VERIFICATION = BLOCKED`) |
