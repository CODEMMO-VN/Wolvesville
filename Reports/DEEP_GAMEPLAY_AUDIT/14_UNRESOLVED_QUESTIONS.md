# 14 — Unresolved Questions & Open Verification Items (`5.41.1874`)

**Verification Classification:** `UNVERIFIED` (requires live iOS `5.41.1874` device execution or server-side staging telemetry)

---

## 1. Open Runtime & Device Questions

1. **Physical Device Runtime Verification (`c9ae51e` on `5.41.1874`):**
   - Does `Il2CppRuntimeBridge` resolve every `5.41.1874` class, field, and method cleanly without log warnings on a live iPhone running `5.41.1874`?
   - Status: `UNVERIFIED` (no live device logs for `c9ae51e` on `5.41.1874` captured in this session).

2. **`F-002` (`OUT TO HOME`) Backend Penalty Classification:**
   - When `WaitGameConnectionCleanUpAndBackToHome` (`0x5C35ACC`) is invoked without `SendQuitGameMessage` (`0x5C33A10`), does the Wolvesville `5.41.1874` backend classify the disconnect as a Flee after session timeout and apply Reputation/Rank penalties?
   - Status: `UNVERIFIED` (server-side state machine; cannot be proven from client binary alone).

3. **`5.41.1874` `Nameless` / `Sworn Ally` / `Necromancer` Live Payloads:**
   - In live `5.41.1874` matches, what exact `gangPublic`, `namelessGangSworn`, and `_allySignature` values are populated by `OnAllyResponse` for non-allied vs allied players?
   - Status: `UNVERIFIED` (metadata fields `STATIC VERIFIED`; live runtime values require live match packet/memory inspection).

4. **`MessageLogInGame.seatIdx` Population for `isHideSeat == true` in `5.41.1874`:**
   - For `Hell=6`, `InJail=4`, and `InBed=5` channels in `5.41.1874`, does the server still populate `seatIdx` (`0x7C`) when `isHideSeat` (`0x81`) is true, or does it send `-1` / sentinel?
   - Status: `UNVERIFIED` on live `5.41.1874` server.

5. **End-to-End Scene Transition & Background/Foreground Stress on `5.41.1874`:**
   - Does `flushLoginPreferencesIfNeeded` on `UIApplicationWillTerminateNotification` and repeated Home ↔ Match ↔ Home transitions execute without Unity IL2CPP thread-attachment assertions on `5.41.1874`?
   - Status: `UNVERIFIED` on physical device (`UNIT TEST VERIFIED` only in simulation).
