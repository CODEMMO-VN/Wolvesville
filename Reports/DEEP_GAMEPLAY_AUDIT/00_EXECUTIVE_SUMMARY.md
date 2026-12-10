# 00 — EXECUTIVE SUMMARY: WOLVESVILLE 5.41.1874 DEEP GAMEPLAY AUDIT

- **Target Binary:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.41.1874.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.41.1874` / `54101874`)
- **UnityFramework:** ARM64 (`cryptid=0`), UUID `775a8a81-2326-33e2-9fdf-1ee33d79b989`, `172,203,440` bytes
- **Metadata:** `global-metadata.dat` v31 (`24,380,380` bytes), `25,318` types (`dump_541/dump.cs`)
- **Skills Applied:** `systematic-debugging`, `code-review-checklist`, `testing-patterns`, `game-development`, `thorough-coder`, `verify-changes`

## Key Conclusions
1. **Role Scanner:** `LOCAL_ROLE`, `AUTHORIZED_ROLE` (e.g., Werewolf packmates, Seer/Aura/Detective/Inspector investigation results, Sworn Ally, Lover), `PUBLIC_ROLE` (revealed roles, `gangPublic`, dead announcements), and `HISTORICAL_ROLE` (`listRoleInMatchStatus`, `LsGoodRole`, `LsHistory`) are **present in client memory (`STATIC VERIFIED`)**. Unrevealed opponent roles (`SERVER_HIDDEN_ROLE`) are **NOT sent to the client** until server authorization/reveal (`NOT AVAILABLE`).
2. **`5.41.1874` Gameplay Refactor:** Replaced `MediumRevival`/`SetAbilityMedium` with `Revive`/`SetAbilityRevival`, added `Nameless`/`Sworn Ally`/`Borrowed Life`/`Necromancer` (`PlayerData.gangPublic`, `InGameDataAdmin.deadChannelOwnerInDeck`, `namelessGangSworn`, `necromancerReviveRemain`, `PlayerController.MarkSwornAlly`, `ApplyBorrowedLifeIfNeeded`, `DeadCause`), and added `RealTimeManagerPortal.OnAllyResponse` / `_allySignature`.
3. **Runtime & Device Status:** All binary/metadata mappings are **STATIC VERIFIED** and simulated in unit tests (**UNIT TEST VERIFIED**); live match runtime values remain **UNVERIFIED** without a physical device test session.
