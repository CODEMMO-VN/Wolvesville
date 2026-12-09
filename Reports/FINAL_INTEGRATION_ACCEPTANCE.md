# FINAL INTEGRATION, REGRESSION & DEVICE ACCEPTANCE

- **Branch:** `main` (`origin/main`)
- **Latest Code Commit:** `c2ba8b031b9754d86ac70f3ab93a7f21a3c0c3ea`
- **Build Configuration (`Makefile`):** `TARGET := iphone:clang:latest:14.0`, `ARCHS := arm64`, `TWEAK_NAME = AdsControl`, `AdsControl_CFLAGS = -fobjc-arc -fvisibility=hidden -O2 -Wall -Wno-unused-parameter`
- **Target IPA:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`)
- **UnityFramework `LC_UUID`:** `C7D3AED6-EC35-31EC-B0A9-D8678A884E79` (Metadata v31)
- **Latest CI Run:** `48265291374` (`completed` / `success`, `2026-12-09T08:54:02Z` -> `2026-12-09T08:54:51Z`)
- **Latest CI Artifact:** `AdsControl-iOS-ARM64-Theos` (Artifact ID `16263513937`, `319303` bytes, `Expired=False`)
- **Skills Applied:** `systematic-debugging`, `code-review-checklist`, `testing-patterns` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\`)

---

## 1. Cross-Module Integration & Lifecycle Audit

| Component | Shared State / Timers / Observers | Isolation & Cleanup Verified |
|---|---|---|
| `Il2CppRuntimeBridge` | `runOnMainThreadSync:` + `lastBridgeState` + `trackedChatRowHandles` (`uintptr_t`) | Dynamic symbol/field/method resolution; `il2cpp_gchandle_free` on clear/replacement/dealloc; no cross-module mutation |
| `MultiChannelChatManager` | `NSTimer` (live sync), `MultiChannelChatRepository`, `MultiChannelChatFilterPolicy` | Stops timer & frees GCHandles on `Match Ended`, `Session Cleared`, `App Backgrounded`, and `dealloc` |
| `ShowAllPlayerRolesController` / `HiddenRolesManager` | `NSTimer` (`2.0s`), `PlayerRoleRepository`, `PlayerCardRoleRenderer` (`trackedCards`) | Pauses `stopLiveSync` on `App Backgrounded` and resumes on `handleAppDidBecomeActive`; purges records & clears `trackedCards` on `Match Ended` / `Session Cleared` / `dealloc` |
| `MiscManager` / `MiscThrowItemController` | `MiscSettings`, `lastDispatchDate` (`1.0s` cooldown) | Stops active tests on `Match Ended`, `Session Cleared`, `App Backgrounded`, and `dealloc`; never shares state with Chat/Roles |
| `AdsControlPanel` / `AdsControlLifecycle` | `UIWindow` overlay, `NSNotificationCenter` observers | UI layout, tabs, launcher, and theme preserved unchanged; observers removed in `dealloc` |

---

## 2. Defects Fixed Across Prompts 01–05

1. **Prompt 02 (`1849b8c`, `c73f59b`):** Separated `MultiChannelChatFilterPolicy.rawToggleStateForChannel:` from `isChannelEnabled:` in `MultiChannelChatManager.savePolicy` so Active Channel Lock (`InGameDataAdmin.channelChatJoined +0x108`) no longer leaks temporary `YES` overrides into `NSUserDefaults`.
2. **Prompt 03 (`45016e1`, `675a35f`):** Added `+roleNameForRoleCode:` (`RoleCode` enum `2..51`, `TypeDefIndex: 5987`) and switched `Il2CppRuntimeBridge.captureLiveMatchSnapshot` off the incompatible `GangCode` (`2..13`) mapper; added `seat_<seatIdx>` fallback in `applyPlayerCardRoleIndicatorsWithAuthorizedRoles:`, validated `playerId`/`pcPtr` before reusing `trackedCards`, and cleaned `trackedCards` on stage `8/10`.
3. **Prompt 04 (`7606fcb`):** Added ordered 11-step `THROW` diagnostic logging in `MiscThrowItemController.m` (explicitly separating `ClientDispatch=SENT` from `ServerResponse=AWAITING_RESPONSE_THROW_STUFF`) and stopped `miscManager` on `handleAppDidEnterBackground`.
4. **Prompt 05 (`c2ba8b0`):** Paused `ShowAllPlayerRolesController` `liveSyncTimer` in `handleAppDidEnterBackground` and resumed it in `handleAppDidBecomeActive` when `showAllPlayerRoles == YES`.

---

## 3. Build & Verification Results (Current Commit `c2ba8b0`)

- **Static Audit:** `python Tests/static_audit.py` -> `STATIC_AUDIT files=64 checks=285 errors=0`
- **Unit, Regression & Integration Tests:** `python Tests/test_adscontrol_logic.py` -> `Ran 57 tests in 0.034s — OK`
- **ARM64 Theos Build:** GitHub Actions Run `48265291374` (`c2ba8b031b9754d86ac70f3ab93a7f21a3c0c3ea`) -> `completed` / `success`, Artifact `AdsControl-iOS-ARM64-Theos` (`16263513937`, `319303` bytes)
- **Device Verification:** `DEVICE_VERIFICATION_BLOCKED` — No physical jailbroken/signed test iPhone is connected in this Windows environment; live runtime execution, match transitions on device, reconnects, and `ResponseThrowStuff` server confirmation are **NOT TESTED** on device.

---

## 4. Final Acceptance Matrix

| Feature | Source | Binary | Unit Test | Integration | Device | Final |
|---|---|---|---|---|---|---|
| **Runtime Bridge** | `PASS` (`Il2CppRuntimeBridge.m` audited, 10-state machine) | `PASS` (all target RVAs, fields & ARM64 prologues verified in `UnityFramework` `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`) | `PASS` (`TestIl2CppForensicValidation`, `TestIl2CppRuntimeBridgeStateMachine`) | `PASS` (CI Run `48265291374`, Artifact `16263513937`, Static Audit `285/285`) | `NOT TESTED` (`DEVICE_VERIFICATION_BLOCKED`) | `CODE_COMPLETE / DEVICE_VERIFICATION_BLOCKED` |
| **Multi-Channel Chat** | `PASS` (`MultiChannelChat*`, `rawToggleStateForChannel:` fix) | `PASS` (`SwitchChannelOnServerRequest`, `OnReceivedChatMessage`, `Reload`, `channelChatJoined +0x108`) | `PASS` (`TestMultiChannelChatViewer`, `TestActiveChannelLock`, `TestMultiChannelChatForensicAudit`, `TestPrompt02MultiChannelChatAudit`) | `PASS` (`57/57` tests + CI `48265291374`) | `NOT TESTED` (`DEVICE_VERIFICATION_BLOCKED`; secondary channels depend on `SERVER_AUTHORIZATION`) | `CODE_COMPLETE / DEVICE_VERIFICATION_BLOCKED` |
| **Show All Player Roles** | `PASS` (`HiddenRoles*`, `ShowAllPlayerRolesController`, `PlayerCardRoleRenderer`, `roleNameForRoleCode:` fix) | `PASS` (`ShowRevealRoleUI` `0x53CCC68`, `get_isDead` `0x53C5534`, `GetIcon` `0x51ADD34`, `RoleCode` `2..51`) | `PASS` (`TestHiddenRolesModule`, `TestShowAllPlayerRolesCardDisplay`, `TestPrompt03ShowAllPlayerRolesAudit`) | `PASS` (`57/57` tests + CI `48265291374` + background/foreground timer lifecycle) | `NOT TESTED` (`DEVICE_VERIFICATION_BLOCKED`; unrevealed remote roles remain `SERVER_PROTECTED` in production) | `CODE_COMPLETE / DEVICE_VERIFICATION_BLOCKED` |
| **Spam Throw Item** | `PASS` (`Misc*`, 11-step trace, background stop) | `PASS` (`SendThrowItem` `0x557EA50`, `ResponseThrowStuff` `0x557E104`, `UseWeapon` `0x575FCAC`, `OnShowItemThrow` `0x55BB100`, `ItemThrow`) | `PASS` (`test_throw_item_*`, `TestPrompt04ThrowItemAudit`) | `PASS` (`57/57` tests + CI `48265291374`) | `NOT TESTED` (`DEVICE_VERIFICATION_BLOCKED`; live `ResponseThrowStuff` server confirmation untested) | `CODE_COMPLETE / DEVICE_VERIFICATION_BLOCKED` |

---

## 5. Remaining Blocked / Unverified Items

1. **Physical iPhone Runtime Execution (`DEVICE_VERIFICATION_BLOCKED`):** Installing `AdsControl-iOS-ARM64-Theos` (`16263513937`) onto a test iPhone, capturing startup/in-match logs, verifying live match transitions, reconnects, and `ResponseThrowStuff` server responses remain unverified on device.
2. **Server-Protected Data:** Secondary chat channels not delivered by the game server (`NO_AUTHORIZED_DATA`) and unrevealed remote player roles (`SERVER_PROTECTED`) remain bounded by `SERVER_AUTHORIZATION` unless an authorized staging/test feed (`WolvesvilleAuthorizedTestFeedURL`) is configured.
