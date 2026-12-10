# 06 — MATCH STATE ANALYSIS (`5.41.1874`)

- **Source:** `InGameDataAdmin` (`TypeDefIndex: 4588`)
- **`Stage` Enum (`ServerGamePlay.Hubs.Game.Enums.Stage` / `TimeSystem.Stage`):**
  - `Waiting = 1`, `RolePick = 2`, `Night = 3`, `EndNight = 4`, `Day = 5`, `Voting = 6`, `EndVoting = 7`, `EndGame / End = 8`, `DelayResultVoting = 9`, `DelayResultEndgame = 10`.
- **Key Match Fields (`InGameDataAdmin`):**
  - `gameStage` (`0x78`), `gameStageRemainTime` (`0x7C`), `numberNight` (`0x68`), `numberDay` (`0x6C`), `minimumMarkVoteDie` (`0x70`), `gangCodeWin` (`0x74`), `isWin` (`0x160`), `isQuitting` (`0x161`), `_realtimeConnectionState` (`0x180`), `lsPlayerController` (`0x58`, `PlayerController[]`), `lsSeatDead` (`0xB0`), `lsSeatDeadInPhase` (`0x118`), `matchingData` (`0x20` -> `matchId` `0x18`, `mode` `0x50`, `isReconnect` `0x60`).
- **Classification:** `STATIC VERIFIED` (`RUNTIME UNVERIFIED` for live stage transitions).
