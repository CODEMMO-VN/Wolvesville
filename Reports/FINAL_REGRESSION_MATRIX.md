# FINAL REGRESSION MATRIX — WOLVESVILLE TOOLKIT

- **Code Commit:** `c2ba8b031b9754d86ac70f3ab93a7f21a3c0c3ea`
- **Static Audit:** `python Tests/static_audit.py` -> `STATIC_AUDIT files=64 checks=285 errors=0`
- **Unit & Integration Suite:** `python Tests/test_adscontrol_logic.py` -> `Ran 57 tests in 0.031s — OK`
- **ARM64 CI Build:** GitHub Actions Run `48265291374` -> `completed` / `success`, Artifact `AdsControl-iOS-ARM64-Theos` (`16263513937`, `319303` bytes)

---

## Test Suite Coverage Summary

| Test Class / Check | Count | Scope & Verified Behaviors | Latest Result |
|---|---:|---|---|
| `Tests/static_audit.py` | 285 checks (64 files) | Objective-C syntax/wiring, forbidden bypasses, header/source integrity, Makefile | `VERIFIED_TEST` (`0 errors`) |
| `TestActiveChannelLock` | 3 | Lock enforcement for channels `2..6`, channel transitions, preservation of secondary toggles | `VERIFIED_TEST` (`3/3 ok`) |
| `TestAdsControlLogic` | 9 | Concurrent refresh lock, 60-entry log cap, drag vs tap, offline/timeout never spoof Active, safe area, settings clamp | `VERIFIED_TEST` (`9/9 ok`) |
| `TestHiddenRolesModule` | 19 | Match isolation, deduplication, unknown/server-protected preservation, `gangCode` mapping, throw seat clamp & safeguards | `VERIFIED_TEST` (`19/19 ok`) |
| `TestIl2CppForensicValidation` | 4 | `PlayerController[]` vs `List`, null slot filtering, overload resolution, forensic source checks | `VERIFIED_TEST` (`4/4 ok`) |
| `TestIl2CppRuntimeBridgeStateMachine` | 1 | 10-state machine propagation for chat filter & invoke helpers | `VERIFIED_TEST` (`1/1 ok`) |
| `TestMatchEntryCrashGuards` | 2 | `RolePick(2)` / `End(8,10)` deferral & UI readiness guard matrix | `VERIFIED_TEST` (`2/2 ok`) |
| `TestMultiChannelChatForensicAudit` | 4 | 64-bit GCHandle cross-match guards, background/dealloc cleanup, key uniqueness, `None=1`/`pwf=7` isolation | `VERIFIED_TEST` (`4/4 ok`) |
| `TestMultiChannelChatViewer` | 4 | Channel combinations, toggle/live arrival, reconnect/lifecycle, UI isolation | `VERIFIED_TEST` (`4/4 ok`) |
| `TestPrompt02MultiChannelChatAudit` | 1 | `rawToggleStateForChannel:` persistence separated from `lockedChannel` | `VERIFIED_TEST` (`1/1 ok`) |
| `TestPrompt03ShowAllPlayerRolesAudit` | 2 | `RoleCode` (`2..51`) separation from `GangCode`, multi-player fixture association & roster/match isolation | `VERIFIED_TEST` (`2/2 ok`) |
| `TestPrompt04ThrowItemAudit` | 2 | 11-step `THROW` logging, background stop, `ClientDispatch` vs `AWAITING_RESPONSE_THROW_STUFF` state chain | `VERIFIED_TEST` (`2/2 ok`) |
| `TestShowAllPlayerRolesCardDisplay` | 6 | 10-player fixture, death badge preservation, concurrency/race guards, Ads real state separation | `VERIFIED_TEST` (`6/6 ok`) |
| **Total Python Tests** | **57** | **All unit, regression & integration checks** | **`57/57 OK (0.031s)`** |
| **Physical Device Tests** | 0 executed | Startup, live match entry, `ResponseThrowStuff`, reconnect on iPhone | `BLOCKED` (no iPhone attached) |
