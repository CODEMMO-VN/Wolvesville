# PROMPT 02 — MULTI-CHANNEL CHAT EXTREME FUNCTIONAL AUDIT & REPAIR

- **Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST` (`main`)
- **Target IPA:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`, `UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, Metadata v31)
- **Code Commit:** `c73f59b01aa4a3ed9688e568c461b86affc1f7f5`
- **CI Run:** `48262870229` (`completed` / `success`, `2026-12-09T08:39:10Z` -> `2026-12-09T08:40:06Z`)
- **CI Artifact:** `AdsControl-iOS-ARM64-Theos` (Artifact ID `16262883756`, `316533` bytes, `Expired=False`)

---

## 1. Channel Mapping Verification (`VoiceChannel.Type`, `TypeDefIndex: 5993`)

Verified against IL2CPP metadata/dump and `MultiChannelChatModels.h/.m`:

| UI Toggle | `VoiceChannel.Type` | Enum Value | Handling in `MultiChannelChatFilterPolicy` |
|---|---:|---:|---|
| Village | `Public` | `2` | Independent toggle + subject to Active Channel Lock |
| Werewolf | `Werewolves` | `3` | Independent toggle + subject to Active Channel Lock |
| Jailor | `InJail` | `4` | Independent toggle + subject to Active Channel Lock |
| Moon Lady | `InBed` | `5` | Independent toggle + subject to Active Channel Lock |
| Hell | `Hell` | `6` | Independent toggle + subject to Active Channel Lock |
| *(Reserved)* | `None` | `1` | Kept separate; never misclassified as `Public` (`Village`) |
| *(Reserved)* | `pwf` | `7` | Kept separate; never misclassified as `Public` (`Village`) |

---

## 2. End-to-End Dataflow & Root Cause of `NO_AUTHORIZED_DATA`

### Runtime Dataflow

```text
RealTimeManagerPortal.ResponseChatMessage (0x557DD78)
  -> CreateMessageLog (0x557DE58)
  -> InGameEventManager.OnReceivedChatMessagePacket (0x55FCED4)
  -> InGameChatLogController.OnReceivedChatMessage (0x55EA294)
  -> InGameChatLogController._lsMessageViewData (+0x70)
  -> Il2CppRuntimeBridge.captureLiveChatSnapshotWithAllowedChannelMask:applyFilter:
  -> MultiChannelChatRepository.ingestMessages:
  -> MultiChannelChatFilterPolicy (shouldDisplayMessage: + Active Channel Lock via InGameDataAdmin.channelChatJoined +0x108)
  -> InGameChatLogController.Reload() (0x55EC0E0, guarded for stage >= 3 && stage <= 7, _enhancedScroller/_rectChatCanvas/_txtCheckTextSize alive, 64-bit uintptr_t il2cpp_gchandle_*)
```

### Why `NO_AUTHORIZED_DATA` Appears

- **Root Cause:** `SERVER_AUTHORIZATION` — the game client only receives chat packets for channels that the Wolvesville server authorizes and delivers to that client in the current match state.
- **Not a Filter Bug:** `MultiChannelChatRepository` ingests and retains every authorized message delivered to `_lsMessageViewData` (`+0x70`) before applying `MultiChannelChatFilterPolicy`. Toggling a channel OFF only hides matching messages from the filtered output and preserves source records so toggling ON restores buffered messages without data loss.

---

## 3. Active Channel Lock & Bug Found / Fixed

### Active Channel Lock Behavior
- The active joined channel is read from `InGameDataAdmin.channelChatJoined` (`+0x108`), distinct from the user's selected display channels (`rawToggleStateForChannel:`).
- When the player is joined to a channel (`Public=2`, `Werewolves=3`, `InJail=4`, `InBed=5`, or `Hell=6`), `MultiChannelChatFilterPolicy` locks that channel ON so the main chat cannot be hidden while secondary channels remain independently toggleable.

### Defect Found & Repaired (`rawToggleStateForChannel:` Persistence Leak)
- **Bug:** `MultiChannelChatManager.savePolicy` previously persisted `[self.policy isChannelEnabled:ch]`, which included the temporary `lockedChannel` override. Tapping `Reset` or toggling channels while locked into a non-default channel (such as `Werewolf` = `3`) leaked `YES` for that channel into `NSUserDefaults` across matches.
- **Fix:**
  - Added `- (BOOL)rawToggleStateForChannel:(MultiChannelChatChannel)channel;` to `MultiChannelChatFilterPolicy` in `Source/MultiChannelChatModels.h` and `Source/MultiChannelChatModels.m`.
  - Updated `MultiChannelChatManager.savePolicy` in `Source/MultiChannelChatManager.m` to persist `[self.policy rawToggleStateForChannel:ch]` instead of `isChannelEnabled:ch`.
  - Preserved the explicit guard comment `// Do not misclassify None (1) or pwf (7) as one of the 5 user channels` in `Source/MultiChannelChatModels.m`.
  - Added regression test `TestPrompt02MultiChannelChatAudit.test_raw_toggle_persistence_separated_from_active_channel_lock` in `Tests/test_adscontrol_logic.py`.

---

## 4. Verification & Build Results

| Check | Command / Source | Result | Scope / Notes |
|---|---|---|---|
| Static Audit | `python Tests/static_audit.py` | `PASS` | `STATIC_AUDIT files=64 checks=285 errors=0` |
| Unit & Forensic Tests | `python Tests/test_adscontrol_logic.py` | `PASS` | `Ran 53 tests in 0.027s — OK` |
| ARM64 CI Build | GitHub Actions Run `48262870229` (`c73f59b01aa4a3ed9688e568c461b86affc1f7f5`) | `completed` / `success` | Artifact `AdsControl-iOS-ARM64-Theos` (`16262883756`, `316533` bytes) |

---

## 5. Remaining Limitations & Honesty Classification

- **Code & Build:** `CODE_COMPLETE` / `CI_ARM64_BUILT` (static audit `0` errors, `53/53` logic/forensic tests pass, ARM64 artifact built).
- **Physical Device Runtime:** `DEVICE_TEST_REQUIRED` — live iPhone installation and in-match testing of `AdsControl-iOS-ARM64-Theos` (`16262883756`) have not been executed in this environment.
- **Secondary Channel Visibility:** `NO_AUTHORIZED_DATA` (`SERVER_AUTHORIZATION`) remains expected for any channel whose packets are not delivered by the game server to the client.
