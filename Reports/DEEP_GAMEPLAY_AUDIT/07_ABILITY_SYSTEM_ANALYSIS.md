# 07 — ABILITY SYSTEM ANALYSIS (`5.41.1874`)

- **UI & Controller:** `GameAbilityController` (`TypeDefIndex: 4425`) + `PlayerController._abilityController` (`0x440`) + `PlayerController.InvokeAbility(int abilityCode, int nbSeat1, int nbSeat2, int targetGangCode, int targetRoleCode = -1, int targetDayCount = -1, int nbSeat3 = -1)`.
- **Network Dispatch:** `RealTimeManagerPortal.CastAbilityRequest(int abilityCode, int seatIdx1, int seatIdx2 = -1, int targetGangCode = -1, int targetRoleCode = -1)` / `CastAbilityRequest(CastAbilityData data)` (`ClientOpCode.ActionCastAbility = 7`).
- **Server Responses & Rejections:**
  - `ResponseCastRejected(CastRejectedData)` (server rejects invalid target, dead caster, wrong stage, or exhausted cooldown/charges).
  - Role-specific responses: `ResponseAbilitySeerTrueSign`, `ResponseAbilityAuraSeerTrueSense`, `ResponseAbilityDetective`, `ResponseAbilityInspector`, `ResponseAbilityWerewolfLinkedReveal`, `ResponseAbilityBeastTamer`, `ResponseAbilitySantaClausSendGift`, `ResponseWerewolfShaman`.
- **State Fields (`InGameDataAdmin`):** `abilityDay` (`0x88`), `abilityNight` (`0x8C`), `abilityNightSecond` (`0x90`), `castedAbility` (`0x94`), `persistentTargetSeat` (`0x98`), `necromancerReviveRemain` (`0xD4`), `lawyerRemainChance` (`0xD0`), `killerKnifeCount` (`0xF8`).
- **Classification:** `STATIC VERIFIED` (`SERVER AUTHORITY` for ability validation; client cannot bypass server cooldown/target rules).
