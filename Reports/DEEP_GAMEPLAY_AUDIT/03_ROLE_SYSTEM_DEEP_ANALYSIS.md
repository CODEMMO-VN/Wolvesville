# 03 — ROLE SYSTEM DEEP ANALYSIS (`5.41.1874`)

## 1. Architecture Pipeline
`Server Response (RealTimeManagerPortal: OnAnnounceRoleMine / ResponseAbilitySeerTrueSign / ResponseAbilityWerewolfLinkedReveal / ResponseAbilityAuraSeerTrueSense / ResponseAbilityDetective / ResponseAbilityInspector / OnAllyResponse / StageEvent) -> Model Update (InGameDataAdmin, PlayerWerewolfData, PlayerReaperData, RoleStatusItem) -> PlayerData (roleCode @ 0x38, gangNow @ 0x3C, gangPublic @ 0x40, roleCodeOriginal @ 0x44) -> PlayerController (playerData @ 0x30, _curAnnounRole @ 0x3F8, _goMaskRoleRevealed @ 0xC8, _imgRoleRevealed @ 0xD0)`

## 2. `5.41.1874` Special Role Mechanics
- **Nameless / Sworn Ally:** `InGameDataAdmin.namelessGangSworn` (`0xDC`), `PlayerData.gangPublic` (`0x40`), `PlayerController._goNamelessSwornTarget` (`0x2C0`), `_imgNamelessSwornTarget` (`0x2C8`), `MarkSwornAlly`, `RefreshNamelessSwornBadge`, `SetGangPublicIfNeeded`, `ShowNamelessChangeGangFx`, `RealTimeManagerPortal.OnAllyResponse`, `_allySignature`.
- **Necromancer / Revive / Borrowed Life:** `InGameDataAdmin.necromancerReviveRemain` (`0xD4`), `deadChannelOwnerInDeck` (`0xD8`), `get_DeadChannelIconKey()` (`0x5CAD550`), `PlayerController._borrowedLifeEndsAtNight` (`0x158`), `ApplyBorrowedLifeIfNeeded`, `EvaluateRevivePick`, `Revive`, `ReviveAsync`, `SetAbilityRevival` (replaces `MediumRevival` / `SetAbilityMedium` from `5.40.1196`).
- **Death Cause:** `DeadData` (`TypeDefIndex: 2867`: `deathCause` @ `0x18`, `gameStage` @ `0x1C`, `numberTime` @ `0x20`) and `PlayerController.get_DeadCause()`.
- **Classification:** `STATIC VERIFIED` (`RUNTIME UNVERIFIED` on live match).
