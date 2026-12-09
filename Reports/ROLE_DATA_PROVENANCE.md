# Role Data Provenance (`Show All Player Roles`)

## 1. Pipeline: `PlayerData -> RoleDataProvider -> PlayerCardRoleRenderer -> PlayerController UI`

| Role Data Category | Client Source | Provenance & Verification State | Card Rendering Behavior |
|---|---|---|---|
| Local Player (`isMine == YES`) | `PlayerPrivate` -> `PlayerData.roleCode` (`> 1`) | `HiddenRoleStatusVerified` (`IL2CPP Local Player`) | **VERIFIED_STATIC**: Rendered on local player card via `ShowRevealRoleUI()`. |
| Faction Teammates (`PlayerWerewolf`, `PlayerVampire`, `PlayerCupid`, `PlayerReaper`) | Faction channel events -> `PlayerData.roleCode` (`> 1`) | `HiddenRoleStatusVerified` (`IL2CPP Client Runtime`) | **VERIFIED_STATIC**: Rendered on teammate cards when `roleCode > 1`. |
| Officially Revealed Players | `PlayerPublic.RolePublic` / investigative events | `HiddenRoleStatusVerified` | **VERIFIED_STATIC**: Already revealed by game (`originallyRevealed == YES`); preserved untouched. |
| Authorized Test Fixture | `TestDataProvider` HTTPS feed (`WolvesvilleAuthorizedTestFeedURL`) | `HiddenRoleStatusVerified` (validated by `RoleDataValidator`) | **VERIFIED_STATIC**: Temporarily supplies `roleCode` only during `ShowRevealRoleUI()` and restores `liveRoleCode` immediately. |
| Unrevealed Opponents | `PlayerData.roleCode <= 1` (`0` or `RoleCode.Unknown=1`) | `HiddenRoleStatusServerProtected` (`NOT EXPOSED TO CLIENT`) | **VERIFIED_STATIC**: Rejected by `PlayerCardRoleRenderer`; no badge rendered and no role fabricated. |
