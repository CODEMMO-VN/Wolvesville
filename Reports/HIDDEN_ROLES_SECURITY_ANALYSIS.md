# HIDDEN ROLES — GAME ARCHITECTURE & SECURITY ANALYSIS
**Target:** Làng Sói `5.40.1196` (`Payload/LngSi.app/Data/Managed/Metadata/global-metadata.dat`, `magic=0xfab11baf`, `version=31`, `size=23,747,868` bytes)  
**Module:** `SHOW ALL HIDDEN ROLES` (`TEST` tab in `AdsControl.dylib`)

---

## 1. Technical Evidence from `global-metadata.dat`

1. **Role & Faction System:**
   - `GameRole`, `GetGameRole`, `SetGameRole`, `GameRole.GangCode` (`Unknown`, `None`, `Villager`, `Werewolf`, `Killer`, `Fool`, `Cupid`, `HeadHunter`, `Augur`, `Vampire`, `ArmorMan`, `Bomber`, `Reaper`, `Inspector`).
2. **Ability System:**
   - `AbilityCode`, `AbilityId`, `AbilityCooldownMs`, `AbilityDurationMs`, `AbilityDay`, `AbilityNight`, `AbilityNightSecond`, `AbilityVillageVoting`, `AbilityTarget1`, `AbilityTarget2`, `_txtRoleAbility`, `_txtRoleAbilityDescription`.
3. **Role Visibility & Match Lifecycle:**
   - `SignalStartShowPlayerRole`, `OnSignalStartShowPlayerRole`, `RevealRoleNow`, `RevealRoleOriginal`, `ShowRevealRoleUI`, `ShowRevealRoleOriginalUI`.
   - `CheckPlayerIsDead`, `IsDead`, `_isDead`, `IsAlive`.
   - `TimeSystem`, `TimeSystemStageEvent` (`Waiting`, `RolePick`, `Night`, `EndNight`, `Day`, `Voting`, `EndVoting`, `End`, `DelayResultVoting`, `DelayResultEndgame`).
4. **Public Profile vs Hidden Role Separation:**
   - Public profile UI (`IngamePlayerInfoOverlayView`, `FetchPlayerInfoAsync`, `GetPlayerInfoAsync`) is completely separate from hidden in-match role state (`_playerRole`, `RevealRoleNow`, `OnSignalStartShowPlayerRole`).

---

## 2. Security Assessment & Potential Leakage Points (For Authorized Staging Review)

| Area | Symbols Observed | Security Question for Staging Test |
|---|---|---|
| Match-sync role assignment | `SetGameRole`, `_playerRole`, `MiniRoomPlayer` | Are other players' `roleId` / `gangCode` fields masked server-side until `RevealRoleNow` / `End`? |
| Ability event broadcasts | `NoticeGangCodeEvent`, `OnResponseAbilityPermanentTargetGangCode`, `AbilityTarget1/2` | Do ability events leak source player role/faction to non-privileged clients? |
| Death / endgame transitions | `CheckPlayerIsDead`, `TimeSystemStageEvent` | Are role reveals gated strictly to authorized rules, and cleared on `End`? |

---

## 3. Acceptance & Blocked Status

- **SOURCE IMPLEMENTED & UNIT TESTED:** `SHOW ALL HIDDEN ROLES: ON / OFF` switch, `roleAbility`, `roleStatus`, `faction`, `isLocalPlayer`, `playerId`, `verificationStatus`, snapshot replacement (`replaceRecords:forMatchId:`), and match-end/switch-OFF isolation.
- **REAL TEST SESSION VERIFIED:** **BLOCKED: NO AUTHORIZED ROLE DATA SOURCE** — chưa có staging server / `WolvesvilleAuthorizedTestFeedURL` & test accounts từ Wolvesville để kiểm chứng dữ liệu trận thật. Không dùng dữ liệu giả hay danh sách Profile thay thế.
