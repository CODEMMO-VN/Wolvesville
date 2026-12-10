# 05 — PLAYER STATE ANALYSIS (`5.41.1874`)

| State | Source Class & Field | Offset | Origin | Readability Window |
|---|---|---:|---|---|
| Alive / Dead | `PlayerController._isDead` / `InGameDataAdmin.lsSeatDead` | `0x3A5` / `0xB0` | Server (`StageEvent` / Death) | `RolePick..EndGame` |
| Revived / Borrowed Life | `PlayerController._borrowedLifeEndsAtNight`, `InGameDataAdmin.seatWitchRevival` | `0x158` / `0xBC` | Server | `Night..EndGame` |
| Online / Disconnected | `PlayerController.isOnline` | `0x51` | Server | `Waiting..EndGame` |
| Imprisoned (Jailer) | `PlayerData.isImprisoned` / `PlayerController._goImprisoned` / `InGameDataAdmin.seatImprisoned` | `0x58` / `0x78` / `0x12C` | Server (Jailer/Target) | `Night` |
| InBed (Moon Lady) | `PlayerData.isMoonLadyFuck` / `PlayerController._goInBed` | `0x59` / `0x98` | Server (MoonLady/Target) | `Night` |
| Ability Locked / Used | `PlayerData.isLockedAbility` / `PlayerData.isAbilityUsed` / `PlayerController.IsLocalAbilityDisabled` | `0x5A` / `0x5B` | Server + Local | `Night..Voting` |
| Silencer Muted | `PlayerData.isSilencerMuted` | `0x5C` | Server | `Day..Voting` |
| Bomber / Blaster / Anesthetic | `PlayerData.isPlacedBomb` / `isBlasterBombHolder` / `isAnestheticInjected` | `0x5D` / `0x5F` / `0x5E` | Server (Role-scoped or Public) | `Night..Day` |
| Sworn Ally / Gang Public | `PlayerData.gangPublic` / `PlayerController._goNamelessSwornTarget` | `0x40` / `0x2C0` | Server | `RolePick..EndGame` |

- **Classification:** `STATIC VERIFIED` (`RUNTIME UNVERIFIED`).
