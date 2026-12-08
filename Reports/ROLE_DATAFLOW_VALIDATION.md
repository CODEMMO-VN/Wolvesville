# Role Dataflow Validation (`Làng Sói-5.40.1196.ipa`)

## 1. Client-Server Role Transfer Architecture

Inspection of `ServerGamePlay.Hubs.Game.Model.Transfer.*`, `RealTimeManagerPortal` (`TypeDefIndex 4023`), `PlayerInfoData` (`2745`), `PlayerController` (`2741`), `PlayerData` (`2742`), and `GameRole.RoleCode` (`5987`) confirms strict server-authoritative role isolation:

| Data Model / Event | `TypeDefIndex` | Classification | Scope & What Client Receives |
|---|---|---|---|
| `PlayerPrivate` (`OnUpdatePlayerChannelPrivate`, `OnAnnounceRoleMine`) | `5944` | **Local Player** | Sent only to the owning client (`isMine == YES`); populates local `PlayerData.roleCode` (`0x38`) and private ability state. |
| `PlayerPublic` / `PlayerInfoData` (`OnUpdatePlayerChannelPublic`) | `5946` / `2745` | **Public / Officially Revealed** | Broadcast to all clients; carries `rolePublic` / `roleOriginal` only after official reveal (death, public ability, or game end). Unrevealed players carry `RoleCode.Unknown` (`1`). |
| `PlayerWerewolf` / `PlayerWerewolfData` (`OnUpdateWerewolfChannel`) | `5952` / `2747` | **Teammate Information** | Transmitted only to Werewolf faction members (`roleNow`, `werewolfVotingIndex`). |
| `PlayerVampire` / `PlayerVampireData` (`OnVampireResponse`) | `5950` / `2749` | **Teammate Information** | Transmitted only to Vampire faction members (`roleNow`). |
| `PlayerCupid` / `PlayerCupidData` (`OnCupidResponse`) | `5936` / `2748` | **Teammate Information** | Transmitted only to Cupid/Lovers (`roleNow`). |
| `PlayerBomber` / `PlayerBomberData` (`OnBomberResponse`) | `5933` / `2751` | **Teammate / Ability Information** | Transmitted to Bomber channel (`seatIndex`, `infectedAbility`). |
| `PlayerReaper` / `PlayerReaperData` (`OnUpdateReaperChannel`) | `5948` / `2752` | **Teammate Information** | Transmitted only to Reaper faction (`roleNow`). |
| `WerewolfLinkedRevealData` (`OnWerewolfLinkedRevealResponse`), Seer/AuraSeer/Detective/Inspector events | `5961` | **Officially Revealed Information** | Targeted investigative reveals sent only to the investigating player. |
| Unrevealed Opponent Roles | — | **Protected Server-Side Information / Unknown** | Not transmitted to non-authorized clients; `PlayerData.roleCode` remains `1` (`Unknown`) or `0`. |

## 2. Security & Privacy Verification

- `Il2CppRuntimeBridge.m` reads only existing `PlayerData.roleCode` (`0x38`) on live `PlayerController` instances.
- Values `<= 1` (`0` or `RoleCode.Unknown = 1`) are explicitly classified as `HiddenRoleStatusServerProtected` (`"Unknown"`, `"IL2CPP Client (Not Exposed)"`).
- No hidden opponent role data is leaked in client memory (`PlayerPublic` / `PlayerData`), and no roles are fabricated.
