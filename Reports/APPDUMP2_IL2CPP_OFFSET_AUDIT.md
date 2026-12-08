# APPDUMP2 IPA, IL2CPP METADATA & OFFSET VALIDATION AUDIT
**Original IPA:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`, Build `54001196`)  
**Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST`

---

## 1. IPA Integrity & Binary Encryption Status (AppDump2 Export)

| Binary | Size (bytes) | Mach-O Magic / Arch | UUID | `LC_ENCRYPTION_INFO_64` | `LC_SYMTAB` | Decrypted? |
|---|---|---|---|---|---|---|
| `Payload/LngSi.app/LngSi` | `7,676,144` | `0xfeedfacf` / ARM64 (`0x100000c`) | `5475113E-D685-34EF-BFDB-6F8C34D00098` | `cryptid = 0` (`cryptoff=0x4000`, `cryptsize=4096`) | `1,621` syms | **YES (Decrypted)** |
| `UnityFramework` | `162,295,888` | `0xfeedfacf` / ARM64 (`0x100000c`) | `C7D3AED6-EC35-31EC-B0A9-D8678A884E79` | `cryptid = 0` (`cryptoff=0x4000`, `cryptsize=142786560`) | `17,611` syms | **YES (Decrypted)** |
| `global-metadata.dat` | `23,747,868` | IL2CPP v31 (`0xfab11baf`) | N/A | N/A | `28,646` TypeDefs | **YES (Valid v31)** |

- **IL2CPP C API Exports in `UnityFramework`:** `241` `il2cpp_*` symbols verified in `strtab` (`0x95ff400`, `975,624` bytes), including all **16/16** symbols required by `Source/Il2CppRuntimeBridge.m` (`_il2cpp_domain_get`, `_il2cpp_domain_get_assemblies`, `_il2cpp_assembly_get_image`, `_il2cpp_class_from_name`, `_il2cpp_class_get_type`, `_il2cpp_type_get_object`, `_il2cpp_class_get_field_from_name`, `_il2cpp_field_get_value`, `_il2cpp_class_get_method_from_name`, `_il2cpp_runtime_invoke`, `_il2cpp_object_unbox`, `_il2cpp_string_chars`, `_il2cpp_string_length`, `_il2cpp_array_length`, `_il2cpp_object_get_class`, `_il2cpp_array_object_header_size`).

---

## 2. Existing Offset & Mapping Inventory (`Source/*`)

- **Hardcoded RVAs / VAs / Binary Offsets:** **0** (`Select-String -Pattern "0x[0-9a-fA-F]{4,}"` across `Source/*` returned 0 matches).
- **Resolution Strategy:** Dynamic name-based IL2CPP C API lookup (`il2cpp_class_from_name`, `il2cpp_class_get_field_from_name`, `il2cpp_class_get_method_from_name`, `il2cpp_array_object_header_size`) — immune to ASLR slide and minor offset shifts.

| Feature | Resolution Path in `Il2CppRuntimeBridge.m` | Root Cause of Prior Failure (Before `7b52ad1` / `ef22230`) | Current Status |
|---|---|---|---|
| **Match Detection** | `RealTimeManagerPortal._inGameDataAdmin` → `MatchingData.matchId`, `DataAdmin.currentMatchId`, `gameStage` | Previously `TestDataProvider` only checked HTTP URL (`nil`) and `InGameDataAdmin` is non-`MonoBehaviour` (`parentIdx=20593`) | **FIXED (Source + Build)**; iPhone runtime `NOT TESTED` |
| **Player Tracking** | `InGameDataAdmin.lsPlayerController._items/_size` + `FindObjectsOfType(PlayerController)` fallback | Previously returned `@[]`; now reads `PlayerController.isMine`, `SeatIndex`, `get_isDead()`, `PlayerData.id`, `displayName` | **FIXED (Source + Build)**; iPhone runtime `NOT TESTED` |
| **Role-Data Flow** | `PlayerData.roleCode` → `roleNameForGangCodeValue:` (12 `GangCode`s) | Previously never read `PlayerData.roleCode`; unrevealed other players remain `SERVER_PROTECTED` (`Unknown`) | **FIXED (Source + Build)**; other players' hidden roles `SERVER_ONLY` |
| **Ads Diagnostics** | `DataAdmin.IsAllowShowInterstitialAds()` & `Helios.Ads.AdsManager.IsAdsAvailable()` | Previously only ran `NWPathMonitor` | **FIXED (Source + Build)**; iPhone runtime `NOT TESTED` |
| **Voice / `IdxTo` / Throw Item** | `localPlayerDead`, `localPlayerSilencerMuted`, `channelVoiceJoined`, `seatIdxTo` (`1..16`) | Server-enforced SFU `AuthToken`, moderation mute, and `ItemThrow.owned`/cooldown | **CLIENT READOUT + GUARDED HARNESS**; staging `BLOCKED` |

---

## 3. Version Compatibility & Remaining Unknowns

- **Confirmed:** Bundle ID `com.Heallios.WerewolvesVoiceOnline`, Version `5.40.1196`, ARM64, Metadata v31 (`28,646` types).
- **Remaining Unknowns:** On-device `dyld` symbol resolution timing (`dlsym` vs `UnityFramework` lazy load) and live `PlayerData.roleCode` values on physical iPhone (`DEVICE TEST NOT PERFORMED`).
