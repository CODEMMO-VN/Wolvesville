# Final Acceptance Matrix — Show All Player Roles

| Requirement / Claim | Classification | Evidence / Notes |
|---|---|---|
| Original IPA (`5.40.1196`) decrypted ARM64 & Metadata v31 compatibility | **VERIFIED_BINARY** | `UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79` (`cryptid=0`), `CodeRegistration=0x88E0218`. |
| All 9 Show All Player Roles methods & field offsets (`ShowRevealRoleUI`, `_goMaskRoleRevealed`, `_imgRoleRevealed`, `playerData`, `_assetsManager`, `roleCode`, `GetIcon`, `SetActive`, `set_sprite`) | **VERIFIED_BINARY** | `dump/il2cpp_methods.csv`, `dump/il2cpp_fields.csv`, `dump.cs`, `script.json`, and `UnityFramework` ARM64 bytes. |
| `ShowRevealRoleUI()` has no network/audio/popup side effects | **VERIFIED_BINARY** | ARM64 call trace of `0x53CCC68` (`SetActive`, `Enum.ToString`, `ToUpper`, `GetIcon`, `set_sprite`). |
| Toggle-only TEST tab (no player-name / `Unknown` table) | **VERIFIED_STATIC** | `Source/HiddenRolesSectionView.m` + `test_module_and_bridge_wiring`. |
| Match-end timer retention across multiple matches | **FIXED / VERIFIED_STATIC** | `restoreCardIndicatorsOnMatchEnd` in `ShowAllPlayerRolesController.m` & `HiddenRolesManager.m`. |
| Dead-player & originally-revealed badge preservation on toggle OFF | **FIXED / VERIFIED_STATIC** | `originallyRevealed` + `pcPtr` / `get_isDead()` guard in `Il2CppRuntimeBridge.m`. |
| `20`-point regression suite (`10` fixture players, phases, death, match reset) | **VERIFIED_STATIC** | `Tests/test_adscontrol_logic.py` (`Ran 36 tests in 0.020s OK`). |
| ARM64 Theos dylib compilation (`AdsControl-iOS-ARM64-Theos`) | **VERIFIED_STATIC** | GitHub Actions `Build AdsControl iOS (ARM64)` (`conclusion=success`). |
| Live iPhone player-card rendering & before/after screenshots | **BLOCKED / UNVERIFIED** | Requires physical iOS device installation (`NOT TESTED` in this environment). |
