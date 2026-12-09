# PROMPT 03 — SHOW ALL PLAYER ROLES EXTREME SOURCE & DATAFLOW AUDIT

- **Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST` (`main`)
- **Target IPA:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`, `UnityFramework` Mach-O `0xFEEDFACF` ARM64, Metadata v31)
- **Code Commit:** `675a35fc582a4d5fca3d45efae1e1c254d78b847`
- **CI Run:** `48264079061` (`completed` / `success`, `2026-12-09T08:46:31Z` -> `2026-12-09T08:47:23Z`)
- **CI Artifact:** `AdsControl-iOS-ARM64-Theos` (Artifact ID `16262884771`, `318270` bytes, `Expired=False`)
- **Skills Applied:** `systematic-debugging`, `code-review-checklist`, `testing-patterns` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\`)

---

## 1. IL2CPP Metadata & ARM64 Binary Verification (`5.40.1196`)

Independently verified against `dump/tool_based_il2cpp/dump.cs`, `dump/tool_based_il2cpp/script.json`, and raw ARM64 opcodes inside `Payload/LngSi.app/Frameworks/UnityFramework.framework/UnityFramework`:

### Methods & Signatures

| Class | Method | Signature | RVA | ARM64 Prologue (16 bytes LE) |
|---|---|---|---|---|
| `PlayerController` (`2741`) | `ShowRevealRoleUI` | `void PlayerController__ShowRevealRoleUI(PlayerController_o*, const MethodInfo*)` | `0x53CCC68` | `D10143FF A90257F6 A9034FF4 A9047BFD` |
| `PlayerController` (`2741`) | `RevealRoleNow` | `void PlayerController__RevealRoleNow(PlayerController_o*, const MethodInfo*)` | `0x53CCA70` | *(verified in dump/script.json)* |
| `PlayerController` (`2741`) | `RevealRoleOriginal` | `void PlayerController__RevealRoleOriginal(PlayerController_o*, const MethodInfo*)` | `0x53CCE54` | *(verified in dump/script.json)* |
| `PlayerController` (`2741`) | `get_isDead` | `bool PlayerController__get_isDead(PlayerController_o*, const MethodInfo*)` | `0x53C5534` | `394E1400 D65F03C0 A9BE4FF4 A9017BFD` |
| `AssetsManager` (`97`) | `GetIcon` | `UnityEngine_Sprite_o* AssetsManager__GetIcon(AssetsManager_o*, System_String_o*, const MethodInfo*)` | `0x51ADD34` | `D10103FF A90157F6 A9024FF4 A9037BFD` |
| `UnityEngine.GameObject` | `SetActive` | `void UnityEngine_GameObject__SetActive(UnityEngine_GameObject_o*, bool, const MethodInfo*)` | `0x6A80ED0` | `A9BD57F6 A9014FF4 A9027BFD 910083FD` |
| `UnityEngine.GameObject` | `get_activeSelf` | `bool UnityEngine_GameObject__get_activeSelf(UnityEngine_GameObject_o*, const MethodInfo*)` | `0x6A80FE8` | `A9BE4FF4 A9017BFD 910043FD 900156B3` |
| `UnityEngine.UI.Image` | `get_sprite` | `UnityEngine_Sprite_o* UnityEngine_UI_Image__get_sprite(UnityEngine_UI_Image_o*, const MethodInfo*)` | `0x6BA71D4` | `F9406C00 D65F03C0 A9BE4FF4 A9017BFD` |
| `UnityEngine.UI.Image` | `set_sprite` | `void UnityEngine_UI_Image__set_sprite(UnityEngine_UI_Image_o*, UnityEngine_Sprite_o*, const MethodInfo*)` | `0x6B97AB8` | `6DBB23E9 A9015FF8 A90257F6 A9034FF4` |
| `DataAdmin` | `SetGameRole` / `GetGameRole` | `static void SetGameRole(RoleCode)` / `static RoleCode GetGameRole()` | `0x52D1BC0` / `0x52D1C4C` | *(lobby/selected game role, not per-player card)* |

### Fields & Layouts

- `PlayerController` (`TypeDefIndex: 2741`): `playerData` (`0x30`), `isMine` (`0x50`), `_goMaskRoleRevealed` (`0xC8`), `_imgRoleRevealed` (`0xD0`), `SeatIndex` (`0x120`), `_assetsManager` (`0x458`).
- `PlayerData` (`TypeDefIndex: 2742`): `displaySeatIndex` (`0x10`), `id` (`0x20`), `displayName` (`0x28`), `roleCode` (`0x38`, `RoleCode`), `roleCodeOriginal` (`0x40`), `isSilencerMuted` (`0x54`).
- `InGameDataAdmin` (`TypeDefIndex: 4293`): `matchingData` (`0x20`), `lsPlayerController` (`0x58`, `PlayerController[]`), `gameStage` (`0x78`), `isQuitting` (`0x159`).
- `RoleCode` (`TypeDefIndex: 5987`): `Unknown = 1`, `Werewolf = 2`, ..., `Seer = 5`, ..., `Villager = 16`, ..., `Inspector = 48`, `Soul = 50`, `PumpkinJack = 51`.

`Il2CppRuntimeBridge.m` resolves every field and method dynamically by name via `il2cpp_class_get_field_from_name` and `il2cpp_class_get_method_from_name` rather than hardcoding raw binary RVAs/offsets.

---

## 2. Dataflow Forensics

```text
Player Identity (PlayerData.id + fallback seat_<SeatIndex>)
  -> Player Data (InGameDataAdmin.lsPlayerController -> PlayerController.playerData / isMine / get_isDead)
  -> Role Data (PlayerData.roleCode via RoleCode enum 2..51 OR HTTPS WolvesvilleAuthorizedTestFeedURL)
  -> Validation (RoleDataValidator: matchId check, maxAgeSeconds=120s, never promote Unknown/ServerProtected)
  -> PlayerRoleRepository (isolated by activeMatchId; purged on match change or End stage)
  -> ShowAllPlayerRolesController / PlayerCardRoleRenderer
  -> Il2CppRuntimeBridge.applyPlayerCardRoleIndicatorsWithAuthorizedRoles:trackedCards:
       (main-thread, stage >= 3 && stage != 8 && stage != 10, isUnityObjectAlive checks, trackedCards per-card state)
```

### Forensic Verification Checks

1. **Player identity uniqueness:** `PlayerData.id` is unique per player, with deterministic `seat_<SeatIndex>` fallback when `id` is empty.
2. **Seat / card pointer reuse:** `trackedCards` previously keyed only by `%p`. Updated to verify `entry[@"playerId"]` and `entry[@"pcPtr"]` match the live `PlayerController` before reusing tracking state.
3. **Local vs remote isolation:** `isMine` is recorded per-player (`rec.isLocalPlayer = isMine`); local player's `roleCode` is never copied onto other `PlayerData` or `PlayerController` instances.
4. **Match transition & stale data:** `MatchStateTracker` + `PlayerRoleRepository.beginMatchSession:` purge all prior match records on `matchId` change; `HiddenRoleMatchStateEnd` (`stage == 8 || stage == 10`) clears `repository` and restores/clears `trackedCards`.
5. **Destroyed Unity objects:** Every `PlayerController`, `_goMaskRoleRevealed`, `_imgRoleRevealed`, `GameObject`, and `Sprite` pointer is guarded by `isUnityObjectAlive:` before reading or invoking methods.
6. **Restore UI on OFF:** Setting `showAllPlayerRoles = NO` invokes `clearAllCardIndicators` -> `stopLiveSync` + `clearTrackedPlayerCardRoleIndicators:`, restoring `SetActive(NO)` and `origSprite` for all cards not originally revealed and not `get_isDead`.

---

## 3. Defects Found & Fixed

1. **CRITICAL — `RoleCode` vs `GangCode` Mismatch (`HiddenRolesModels.h/.m`, `Il2CppRuntimeBridge.m`):**
   - **Defect:** `Il2CppRuntimeBridge.captureLiveMatchSnapshot` read `PlayerData.roleCode` (`enum RoleCode`, `2..51`) and passed it to `[HiddenRolePlayerRecord roleNameForGangCodeValue:@(roleCode)]`, which used an incompatible `2..13` `GangCode` mapping (`2 -> Villager` instead of `Werewolf`, `5 -> Fool` instead of `Seer`, and `14..51` such as `Villager = 16` -> `Unknown` / `ServerProtected`).
   - **Fix:** Added `+ (NSString *)roleNameForRoleCode:(int32_t)roleCode;` covering all `RoleCode` values `2..51` (`TypeDefIndex: 5987`), kept `roleNameForGangCodeValue:` intact for `TestDataProvider` JSON `gangCode` compatibility, and updated `Il2CppRuntimeBridge.m` to call `roleNameForRoleCode:roleCode`.
2. **Identity Fallback Mismatch (`Il2CppRuntimeBridge.m`):**
   - **Defect:** `captureLiveMatchSnapshot` fell back to `seat_<seatIdx>` when `PlayerData.id` was empty, whereas `applyPlayerCardRoleIndicatorsWithAuthorizedRoles:` did not.
   - **Fix:** Added the matching `seat_<seatIdx>` fallback in `applyPlayerCardRoleIndicatorsWithAuthorizedRoles:`.
3. **Card Identity Validation & End-Stage Cleanup (`Il2CppRuntimeBridge.m`):**
   - **Defect:** `trackedCards` keyed by `%p` did not verify `playerId` / `pcPtr` continuity if a `PlayerController` slot was recreated, and `cardStage == 8 || cardStage == 10` returned early without clearing any remaining `trackedCards`.
   - **Fix:** Added `playerId` + `pcPtr` validation before reusing `trackedCards[key]` and restored/cleared `trackedCards` when `cardStage == 8 || cardStage == 10`.

---

## 4. Role Source Separation & Honesty Classification

| Role Category | Source | Verification Status | Behavior |
|---|---|---|---|
| **Local Player Role** | `PlayerController.isMine == YES` + `PlayerData.roleCode` | `VERIFIED` (`IL2CPP Local Player`) | Read directly from local client runtime; never copied to remote players |
| **Authorized Test Fixture** | HTTPS `WolvesvilleAuthorizedTestFeedURL` (`TestDataProvider`) | `VERIFIED` (when valid & matching `matchId`) | Rendered on matching player cards via `ShowRevealRoleUI()` and restored cleanly |
| **Runtime-Authorized Remote Role** | `PlayerData.roleCode > 1` on `PlayerController` (e.g. dead/officially revealed) | `VERIFIED` (`IL2CPP Client Runtime`) | Preserved intact; `restoreTrackedCardEntry:` skips `get_isDead` and `originallyRevealed` cards |
| **Unverified Remote Role (Production)** | Server-protected (`roleCode <= 1`, no authorized feed) | `SERVER_PROTECTED` / `Unknown` | Never fabricated, never inferred, never promoted to `VERIFIED` |

---

## 5. Verification Results

- **Static Audit:** `python Tests/static_audit.py` -> `STATIC_AUDIT files=64 checks=285 errors=0`
- **Unit & Multi-Player Fixture Tests:** `python Tests/test_adscontrol_logic.py` -> `Ran 55 tests in 0.033s — OK` (including `TestPrompt03ShowAllPlayerRolesAudit.test_role_code_enum_separation_from_gang_code_in_source` and `test_multi_player_fixture_association_roster_change_and_restore`)
- **ARM64 CI Build:** GitHub Actions Run `48264079061` (`675a35fc582a4d5fca3d45efae1e1c254d78b847`) -> `completed` / `success`, Artifact `AdsControl-iOS-ARM64-Theos` (`16262884771`, `318270` bytes)
- **Device Status:** `DEVICE_TEST_REQUIRED` (physical iPhone execution has not been performed in this environment; **not** `VERIFIED_DEVICE`).
