# IL2CPP Extraction Summary (`Làng Sói-5.40.1196.ipa`)

## 1. Source Binary & Metadata Provenance

| Artifact | Value |
|---|---|
| Original IPA | `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa` |
| Bundle ID / Version | `com.Heallios.WerewolvesVoiceOnline` (`5.40.1196`) |
| `UnityFramework` Size | `162,295,888` bytes |
| `UnityFramework` SHA-256 | `550d98de45619c72888a167a4ef3ccdfafb03eac79e9942372cb7adeff62e9b9` |
| `UnityFramework` UUID | `C7D3AED6-EC35-31EC-B0A9-D8678A884E79` (`cryptid=0`, decrypted ARM64 Mach-O) |
| `global-metadata.dat` Size | `23,747,868` bytes |
| `global-metadata.dat` SHA-256 | `e6afa254b83ee61d5dfd264a26afb28f330fff58297cfa710563339b8e5759ee` |
| Metadata Magic / Version | `0xFAB11BAF` / Version `31` |
| Mach-O Code Sections | `__TEXT.__text` (`0x4000`..`0x23A7A84`), `__TEXT.il2cpp` (`0x23A7A84`..`0x6E8BEAC`) |

## 2. Tool-Based IL2CPP Extraction (`Perfare/Il2CppDumper v6.7.46`)

- **Tool:** `Perfare/Il2CppDumper v6.7.46` (`Il2CppDumper-win-v6.7.46.zip`, SHA-256 `f5fc60dfc5c034c1ff3fc651514416ebd47658a63493207734537fd25fa2dea2`)
- **Command Executed:**
  ```text
  Il2CppDumper.exe UnityFramework global-metadata.dat C:\Users\ADMIN\Downloads\GAME\TEST\dump\tool_based_il2cpp
  ```
- **Recovered IL2CPP Registration Tables (from `il2cppdumper.log`):**
  - `CodeRegistration`: `0x88E0218`
  - `MetadataRegistration`: `0x8B89D48`
  - Exit Code: `0`
- **Generated Tool Artifacts in `dump/tool_based_il2cpp/`:**
  - `dump.cs` (full reconstructed C# types, field offsets, method signatures, RVAs)
  - `script.json` (`ScriptMethod`: `347,179`, `ScriptString`: `35,160`, `ScriptMetadata`: `25,093`, `ScriptMetadataMethod`: `51,394`, `Addresses`: `378,330`)
  - `il2cpp.h`
  - `stringliteral.json`
  - `DummyDll/`
  - `il2cppdumper.log`

## 3. Automated Metadata CSV Extraction (`Tools/extract_il2cpp_mappings.py`)

Generated reproducible CSV tables in `dump/`:
- `dump/il2cpp_types.csv`: `28,646` TypeDefinitions
- `dump/il2cpp_fields.csv`: `116,557` FieldDefinitions
- `dump/il2cpp_methods.csv`: `193,119` MethodDefinitions with metadata tokens
- `dump/il2cpp_method_mappings.csv`: `904` targeted game/engine method rows (marked `UNRESOLVED_STATIC_CODE_REGISTRATION` in standalone metadata parser, resolved to exact native RVAs in `dump/tool_based_il2cpp/dump.cs` and `script.json` via `Il2CppDumper v6.7.46`)
- `dump/il2cpp_unresolved.csv`: `904` entries tracked prior to `Il2CppDumper` binary registration recovery

## 4. Verified Native RVAs & Field Offsets for Core Runtime Targets

All verified RVAs reside within `__TEXT.il2cpp` (`0x23A7A84`..`0x6E8BEAC`) with valid ARM64 prologues in `UnityFramework`:

| Type (`TypeDefIndex`) | Member | Kind | Offset / RVA | Signature / Type |
|---|---|---|---|---|
| `UnityEngine.Object` (`19084`) | `m_CachedPtr` | Field | `0x10` | `IntPtr` |
| `UnityEngine.Object` (`19084`) | `FindObjectOfType(Type)` | Method | RVA `0x6A8B21C` | `public static Object FindObjectOfType(Type type)` |
| `UnityEngine.Object` (`19084`) | `FindObjectsOfType(Type)` | Method | RVA `0x6A8A808` | `public static Object[] FindObjectsOfType(Type type)` |
| `RealTimeManagerPortal` (`4023`) | `_inGameDataAdmin` | Field | `0x190` | `InGameDataAdmin` |
| `InGameDataAdmin` (`4293`) | `matchingData` | Field | `0x20` | `MatchingData` |
| `InGameDataAdmin` (`4293`) | `lsPlayerController` | Field | `0x58` | `PlayerController[]` (raw array) |
| `InGameDataAdmin` (`4293`) | `gameStage` | Field | `0x78` | `TimeSystem.Stage` (`int32`) |
| `InGameDataAdmin` (`4293`) | `channelVoiceJoined` | Field | `0x104` | `TimeSystem.Type` (`int32`) |
| `MatchingData` (`1377`) | `matchId` | Field | `0x18` | `string` |
| `DataAdmin` (`1161`) | `currentMatchId` | Field | `0x50` | `string` |
| `DataAdmin` (`1161`) | `IsAllowShowInterstitialAds()` | Method | RVA `0x59D78E0` | `public bool IsAllowShowInterstitialAds()` |
| `PlayerController` (`2741`) | `playerData` | Field | `0x30` | `PlayerData` |
| `PlayerController` (`2741`) | `isMine` | Field | `0x50` | `bool` |
| `PlayerController` (`2741`) | `SeatIndex` | Field | `0x120` | `int` |
| `PlayerController` (`2741`) | `get_isDead()` | Method | RVA `0x53C5534` | `public bool get_isDead()` |
| `PlayerData` (`2742`) | `id` | Field | `0x20` | `string` |
| `PlayerData` (`2742`) | `displayName` | Field | `0x28` | `string` |
| `PlayerData` (`2742`) | `roleCode` | Field | `0x38` | `GameRole.RoleCode` (`int32`) |
| `PlayerData` (`2742`) | `isSilencerMuted` | Field | `0x54` | `bool` |
| `Helios.Ads.AdsManager` (`7679`) | `IsAdsAvailable(AdType)` | Method | RVA `0x59BA8D4` | `public bool IsAdsAvailable(AdType adType)` (`BANNER=0`, `REWARD_VIDEO=1`, `INTERSTITIAL=2`) |
