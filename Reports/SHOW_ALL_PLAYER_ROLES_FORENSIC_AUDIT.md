# SHOW ALL PLAYER ROLES FORENSIC AUDIT

- **Code Commit:** `269b8c4412ccd560ea117610d6a05a94273b74cf`
- **CI Run / Artifact:** `48270542810` (`completed` / `success`) | `AdsControl-iOS-ARM64-Theos` (`16267071878`, `363552` bytes)

## 1. Audited Components & Binary Mappings
- `PlayerController` (`2741`): `ShowRevealRoleUI` (`0x53CCC68`), `get_isDead` (`0x53C5534`), `playerData` (`0x30`), `isMine` (`0x50`), `_goMaskRoleRevealed` (`0xC8`), `_imgRoleRevealed` (`0xD0`), `SeatIndex` (`0x120`), `_assetsManager` (`0x458`).
- `PlayerData` (`2742`): `id` (`0x20`), `displayName` (`0x28`), `roleCode` (`0x38`, `RoleCode` `5987` values `2..51`).
- `AssetsManager.GetIcon` (`0x51ADD34`), `GameObject.SetActive` (`0x6A80ED0`), `Image.set_sprite` (`0x6B97AB8`).

## 2. Root Causes & Repairs
1. **`RoleCode` vs `GangCode` mismatch (`HiddenRolesModels.m`, `Il2CppRuntimeBridge.m`):** Replaced `roleNameForGangCodeValue:` call on `PlayerData.roleCode` with `roleNameForRoleCode:` (`2..51`).
2. **Card identity & end-stage cleanup (`Il2CppRuntimeBridge.m`):** Added `seat_<seatIdx>` fallback, `playerId`/`pcPtr` validation before reusing `trackedCards`, and `trackedCards` restore/clear on stage `8/10`.
3. **Background/foreground timer lifecycle (`AdsControlLifecycle.m`):** Pauses `ShowAllPlayerRolesController` `liveSyncTimer` on background and resumes on foreground when enabled.

## 3. Honesty & Server Boundaries
- Local player role (`isMine == YES`) and officially revealed roles (`get_isDead` / `roleCode > 1`) are read from `PlayerData.roleCode`.
- Unrevealed remote players in production return `SERVER_PROTECTED` / `ROLE_DATA_UNAVAILABLE` unless supplied by an authorized staging feed (`WolvesvilleAuthorizedTestFeedURL`).
- `DEVICE_RUNTIME_PASS`: `UNVERIFIED` (requires physical iPhone).
