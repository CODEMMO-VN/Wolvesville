# THREE MODULE TEST MATRIX

- **Static Audit:** `python Tests/static_audit.py` -> `STATIC_AUDIT files=74 checks=335 errors=0` (`STATIC_PASS`)
- **Test Suite:** `python Tests/test_adscontrol_logic.py` -> `Ran 61 tests in 0.028s — OK` (`UNIT_TEST_PASS` / `INTEGRATION_PASS`)
- **CI Build:** Run `48270542810` (`completed` / `success`), Artifact `AdsControl-iOS-ARM64-Theos` (`16267071878`, `363552` bytes) (`ARM64_BUILD_PASS`)

| Module | Covered Cases | Result |
|---|---|---|
| **Multi-Channel Chat** | 5-channel fixture (`Village..Hell`), `NOT_DELIVERED` when channel empty, out-of-order timestamps, duplicate keys, toggle ON/OFF preservation, Active Channel Lock, `None=1`/`pwf=7` isolation, `rawToggleStateForChannel:` persistence | `UNIT_TEST_PASS` / `INTEGRATION_PASS` |
| **Show All Player Roles** | Multi-player cards, `RoleCode 2..51` vs `GangCode`, `ROLE_DATA_UNAVAILABLE`/`SERVER_PROTECTED` preservation, player leave, roster change, `RolePick(2)` card deferral, toggle OFF UI restore | `UNIT_TEST_PASS` / `INTEGRATION_PASS` |
| **Spam Throw Item** | `InGameDataAdmin.itemThrow` + `ThrowItemsModel.listThrowItems` fallback (skip `isGift`), `NO_OWNED_ITEMS`, invalid target seat, match inactive stop, `1.5s` auto-throw timer, toggle OFF & background cleanup, `CLIENT_DISPATCHED` vs `ResponseThrowStuff` | `UNIT_TEST_PASS` / `INTEGRATION_PASS` |
| **Debug System & Bridge** | 10-state machine, 250-event ring buffer, error aggregation, Debug ON/OFF, 7-file ZIP export, failure codes | `UNIT_TEST_PASS` / `INTEGRATION_PASS` |
