# SHOW ALL PLAYER ROLES DATAFLOW AUDIT REPORT

## 1. Per-Player Dataflow Trace
`TestDataProvider` (`WolvesvilleAuthorizedTestFeedURL` HTTPS feed OR `Il2CppRuntimeBridge.captureLiveMatchSnapshot`) → `RoleDataValidator` (validates `matchId`, `maxAgeSeconds = 120s`, preserves `ServerProtected` as `Unknown`) → `PlayerRoleRepository` (per-`matchId` isolated) → `ShowAllPlayerRolesController` → `PlayerCardRoleRenderer` → `Il2CppRuntimeBridge.applyPlayerCardRoleIndicatorsWithAuthorizedRoles:trackedCards:`.

## 2. Per-Player Verification
- Iterates `InGameDataAdmin.lsPlayerController[]` (`0x58`), reading each `PlayerController`'s own `playerData` (`0x30`) → `id` (`0x20`) and `roleCode` (`0x38`). Never copies the local player's role to other cards.
- Defers card UI mutation during `Waiting (1)`, `RolePick (2)`, and `End (8, 10)` (`02fd1cd`) and checks `_goMaskRoleRevealed` (`0xC8`), `_imgRoleRevealed` (`0xD0`), and `_assetsManager` (`0x458`) before calling `PlayerController.ShowRevealRoleUI()` (`0x53CCC68`).
- Restores original `roleCode` immediately and restores `maskObj` / `origSprite` when disabled or when a match ends.

## 3. Status
- **Source / Binary / Unit Tests:** `VERIFIED_SOURCE` / `VERIFIED_BINARY` / `VERIFIED_TEST`.
- **Live Multi-Player Fixture on Device:** `BLOCKED` (requires physical iPhone + authorized staging feed or live match).
