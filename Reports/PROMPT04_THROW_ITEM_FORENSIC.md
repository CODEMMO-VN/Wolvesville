# PROMPT 04 — THROW ITEM MODULE EXTREME FUNCTIONAL AUDIT

- **Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST` (`main`)
- **Target IPA:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`, `UnityFramework` ARM64, Metadata v31)
- **Code Commit:** `7606fcb2e865aacc9401b7db6001655b185dd8d4`
- **CI Run:** `48264783690` (`completed` / `success`, `2026-12-09T08:50:55Z` -> `2026-12-09T08:51:51Z`)
- **CI Artifact:** `AdsControl-iOS-ARM64-Theos` (Artifact ID `16265655309`, `319203` bytes, `Expired=False`)
- **Skills Applied:** `systematic-debugging`, `code-review-checklist`, `testing-patterns` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\`)

---

## 1. IL2CPP Dump & ARM64 Binary Mapping Report (`5.40.1196`)

| Class | Symbol | Signature / Type | RVA / Field Offset | ARM64 Prologue (16 bytes LE) |
|---|---|---|---|---|
| `RealTimeManagerPortal` | `SendThrowItem` | `void (int32_t seatIdxFrom, int32_t seatIdxTo, System_String_o* itemId, int32_t quantity)` | `0x557EA50` | `A9BB67FA A9015FF8 A90257F6 A9034FF4` |
| `RealTimeManagerPortal` | `ResponseThrowStuff` | `void (ServerGamePlay_Hubs_Game_Enums_ThrowItemData_o* throwItemData)` | `0x557E104` | `A9BC5FF8 A90157F6 A9024FF4 A9037BFD` |
| `ThrowItemsModel` (`5444`) | `UseWeapon` | `UniTask (System_String_o* id_weapon, System_String_o* instanceId, System_String_o* targetId)` | `0x575FCAC` | `D10243FF A9055FF8 A90657F6 A9074FF4` |
| `GameMiscController` | `OnShowItemThrow` | `void (int32_t seatIdxFrom, int32_t seatIdxTo, System_String_o* idItemThrow, int32_t quantity)` | `0x55BB100` | `D10283FF A90567FA A9065FF8 A90757F6` |
| `InGameDataAdmin` (`4293`) | `itemThrow` | `ItemThrow` | Field `+0x28` | *(resolved dynamically by name)* |
| `ItemThrow` (`5434`) | `item_id`, `tem_name`, `quantity`, `owned`, `itemInstanceID` | `string`, `string`, `int`, `int`, `string` | `0x10`, `0x18`, `0x20`, `0x40`, `0x48` | *(verified exact field `tem_name`)* |

---

## 2. Source Call Graph & Lifecycle Wiring

```text
MiscSectionView (UISwitch / UISlider 1..16 / "Validate & Throw (1x)" UIButton)
  -> MiscManager (setSpamThrowEnabled:, setThrowTargetSeatIndex:, runThrowDiagnosticAndExecute:, stopActiveTestsForReason:)
     -> MiscSettings (NSUserDefaults: kMiscSpamThrowKey, kMiscThrowTargetSeatKey clamped 1..16)
     -> MiscThrowItemController (applyEnabled:, runDiagnosticWithTargetSeat:executeAuthorizedThrow:, stopForReason:)
        -> Il2CppRuntimeBridge.inspectOrExecuteThrowItemWithEnabled:targetSeatIndex:executeSingleAuthorizedThrow:
           -> RealTimeManagerPortal.SendThrowItem(seatFrom, seatTo, itemId, 1) [Client Dispatch]
           -> AdsDiagnosticLogger (11-step THROW trace)
  Lifecycle Cleanup:
     - Match Ended / Session Cleared (AdsControlPanel.m): [weakMisc stopActiveTestsForReason:@"Match Ended" / @"Session Cleared"] + [weakSelf.miscView render]
     - App Background (AdsControlLifecycle.m): [self.miscManager stopActiveTestsForReason:@"App Backgrounded"]
     - Dealloc (AdsControlLifecycle.m): [self.miscManager stopActiveTestsForReason:@"Lifecycle Dealloc"]
```

---

## 3. 11-Step Action State Trace (Client Dispatch vs Server Response)

Note: Earlier screenshot showing `MODULE_DISABLED` reflected the module being **OFF**, which is expected behavior rather than a defect.

| Step | Stage | Logged Output / Diagnostic Code |
|---:|---|---|
| 1 | Module OFF | `ThrowItemDiagModuleDisabled` (`MODULE_DISABLED`) |
| 2 | Module ON | `Step 1-2: Module=ON \| TargetSeat=<1..16> \| Mode=ValidateOnly/Execute(1x)` |
| 3 | Runtime Initialized | `il2cppLoaded` checked via `ensureResolved` (`IL2CPP_NOT_READY` if unloaded) |
| 4 | Runtime Bridge Ready | `RealTimeManagerPortal`, `InGameDataAdmin`, `PlayerController`, `ItemThrow`, `SendThrowItem(4)` & fields verified |
| 5 | Match State Valid | `portalObj` & `inGameObj` alive, `!isQuitting`, `gameStage > 0 && != 8 && != 10`, `localSeat > 0` (`INVALID_MATCH_STATE`) |
| 6 | Item State Valid | `InGameDataAdmin.itemThrow` present, `item_id.length > 0`, `MAX(owned, quantity) > 0` (`ITEM_NOT_AVAILABLE`) |
| 7 | Target Seat Valid | `targetSeatIdx` in `1..16` and found in active `lsPlayerController[]` (`INVALID_TARGET`) |
| 8 | Action Validation | Client cooldown `>= 1.0s` enforced (`ACTION_REJECTED` if `< 1.0s`) |
| 9 | Client Dispatch | `EXECUTION_CONFIRMED (Client Dispatch): SendThrowItem(...)` via `il2cpp_runtime_invoke` (`Step 8-10: ClientDispatch=SENT`) |
| 10 | Server Response | Explicitly logged as `ServerResponse=AWAITING_RESPONSE_THROW_STUFF` (`ResponseThrowStuff` / `OnShowItemThrow`); client invoke alone is **never** claimed as server-accepted |
| 11 | UI Result | `Step 11 (UI): [<code>] <detail>` rendered in `MiscSectionView.statusLabel` |

---

## 4. Defects Found & Fixed

1. **Missing Step-by-Step Audit Logs (`MiscThrowItemController.m`):** Added structured `Step 1-2`, `Step 3-7`, `Step 8-10 (ClientDispatch=SENT | ServerResponse=AWAITING_RESPONSE_THROW_STUFF)`, and `Step 11 (UI)` logging via `AdsDiagnosticLogger`.
2. **Missing Background Stop Hook (`AdsControlLifecycle.m`):** Added `[self.miscManager stopActiveTestsForReason:@"App Backgrounded"];` inside `handleAppDidEnterBackground` alongside `chatManager stopLiveSync`.

---

## 5. Verification Results

- **Static Audit:** `python Tests/static_audit.py` -> `STATIC_AUDIT files=64 checks=285 errors=0`
- **Unit & Integration Tests:** `python Tests/test_adscontrol_logic.py` -> `Ran 57 tests in 0.032s — OK` (including `TestPrompt04ThrowItemAudit.test_throw_item_11_step_logging_background_stop_and_dispatch_distinction` and `test_throw_item_11_step_state_chain_simulation`)
- **ARM64 CI Build:** GitHub Actions Run `48264783690` (`7606fcb2e865aacc9401b7db6001655b185dd8d4`) -> `completed` / `success`, Artifact `AdsControl-iOS-ARM64-Theos` (`16265655309`, `319203` bytes)
- **Device Runtime Status:** `DEVICE_TEST_REQUIRED` (physical iPhone execution & live `ResponseThrowStuff` server confirmation have not been run in this environment).
