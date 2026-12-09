# Show All Player Roles — Final Audit (`Làng Sói-5.40.1196.ipa`)

## 1. Executive Summary

Independent verification of `Show All Player Roles` against `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`, `UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, `cryptid=0`, Metadata v31):
- All `9` reported methods/fields used by `PlayerCardRoleRenderer` / `Il2CppRuntimeBridge.m` are **VERIFIED_BINARY** and **VERIFIED_STATIC**.
- Two concrete lifecycle defects discovered during this audit were **FIXED**:
  1. Match-end cleanup previously stopped the `2.0s` sync timer (`clearAllCardIndicators` -> `stopLiveSync`), breaking subsequent matches. Added `restoreCardIndicatorsOnMatchEnd` in `ShowAllPlayerRolesController` so the timer stays active across matches while the toggle is ON, and wired `clearAllCardIndicators` into `AdsControlLifecycle.dealloc`.
  2. Toggle-OFF restoration previously risked hiding `_goMaskRoleRevealed` on players who died during the match (`get_isDead() == YES`, where the game itself reveals dead players' roles). Added `pcPtr` + `PlayerController.get_isDead()` (`0x53C5534`) guard inside `restoreTrackedCardEntry:`.
- Physical iPhone live-match execution and screenshots remain **BLOCKED / VERIFIED_DEVICE = NOT TESTED** (no physical iOS device connected in this environment).

## 2. Ten Independent Review Passes

| Pass | Review Target | Outcome | Evidence |
|---|---|---|---|
| 1 | IPA Identity & Binary Compatibility | **VERIFIED_BINARY** | `LngSi` UUID `5475113E-D685-34EF-BFDB-6F8C34D00098` (`cryptid=0`); `UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79` (`cryptid=0`), ARM64 (`0x100000c`). |
| 2 | Metadata-to-Native Method Mapping | **VERIFIED_BINARY** | `Perfare/Il2CppDumper v6.7.46` (`CodeRegistration=0x88E0218`, `MetadataRegistration=0x8B89D48`), `script.json` & ARM64 prologues verified. |
| 3 | Field Offset & Object Layout Mapping | **VERIFIED_BINARY** | `il2cpp_fields.csv` + `dump.cs` + `il2cpp.h`: `_goMaskRoleRevealed` `0xC8`, `_imgRoleRevealed` `0xD0`, `playerData` `0x30`, `_assetsManager` `0x458`, `PlayerData.roleCode` `0x38`. |
| 4 | `PlayerController` Resolution | **VERIFIED_STATIC** | `InGameDataAdmin.lsPlayerController` (`0x58`, `PlayerController[]` `Il2CppArray*` header `32` bytes) + non-generic `FindObjectsOfType(Type)` fallback + `m_CachedPtr != NULL` & `isQuitting` guard. |
| 5 | `PlayerData` & Player ID Association | **VERIFIED_STATIC** | Keyed by `PlayerController*` pointer (`%p`) and matched by `PlayerData.id` (`0x20`) -> `authorizedRoleCodesByPlayerId[pid]`. |
| 6 | `RoleDataProvider` Provenance | **VERIFIED_STATIC** | `TestDataProvider.m` + `RoleDataValidator.m`: distinguishes local/teammate/revealed (`liveRoleCode > 1`), authorized HTTPS test fixture, and `SERVER_PROTECTED` (`<= 1`). Never fabricates roles. |
| 7 | Sprite Lookup & Card Rendering | **VERIFIED_BINARY** | ARM64 inspection of `ShowRevealRoleUI @ 0x53CCC68` confirms it calls `GameObject.SetActive(true)`, `Enum.ToString()`, `String.ToUpper()`, `AssetsManager.GetIcon(0x51ADD34)`, `Image.set_sprite(0x6B97AB8)`, with zero network/audio side effects. |
| 8 | Timer, Lifecycle & Memory Safety | **FIXED / VERIFIED_STATIC** | Non-accumulating `2.0s` `NSTimer` (`if (self.liveSyncTimer) return;`), `__weak` guards, `restoreCardIndicatorsOnMatchEnd` across matches, `dealloc` cleanup in `AdsControlLifecycle.m`. |
| 9 | Toggle OFF/ON Restoration & Regression | **FIXED / VERIFIED_STATIC** | `originallyRevealed` + `get_isDead()` guard preserves game-owned badges (like slots 9/10 and dead players); `36` unit/regression tests pass. |
| 10 | Actual Device Rendering & Evidence | **BLOCKED (No Device)** | ARM64 Theos CI build succeeds; on-device iPhone execution & screenshots require physical iOS hardware (`NOT TESTED`). |
