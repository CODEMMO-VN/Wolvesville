# MULTI-CHANNEL CHAT — EXTREME FORENSIC AUDIT REPORT

**Target Binary:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, v`5.40.1196`, ARM64 `UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, `cryptid = 0`, IL2CPP Metadata v31)  
**Baseline Commit:** `70efd339ea4f8308d58d5576069b44d9696562de` (CI Run `48253353815`, Artifact `16258489411`)  
**Final Audited Commit:** `1aad050fdc3ca50d67f34f65059b9fc8552b5235` (`main`)  
**Final CI Build:** GitHub Actions Run `48254219387` (`completed` / `success`)  
**Final CI Artifact:** `16260661160` (`AdsControl-iOS-ARM64-Theos`, `312,506` bytes)  
**Physical Device Verification:** `BLOCKED` (no physical iPhone test run / authorized staging match data executed in this session)

---

## 1. Files Audited & Modified

### Files Audited
- `dump/tool_based_il2cpp/dump.cs`, `dump/tool_based_il2cpp/script.json`, `dump/tool_based_il2cpp/stringliteral.json`, `dump/il2cpp_methods.csv`, `dump/il2cpp_fields.csv`
- `Source/Il2CppRuntimeBridge.h`, `Source/Il2CppRuntimeBridge.m`
- `Source/MultiChannelChatModels.h`, `Source/MultiChannelChatModels.m`
- `Source/MultiChannelChatRepository.h`, `Source/MultiChannelChatRepository.m`
- `Source/MultiChannelChatManager.h`, `Source/MultiChannelChatManager.m`
- `Source/MultiChannelChatSectionView.h`, `Source/MultiChannelChatSectionView.m`
- `Source/AdsControlPanel.h`, `Source/AdsControlPanel.m`, `Source/AdsControlLifecycle.m`
- `Tests/static_audit.py`, `Tests/test_adscontrol_logic.py`

### Files Modified During Audit Fixes (`1aad050`)
- `Source/MultiChannelChatModels.h`, `Source/MultiChannelChatModels.m`
- `Source/MultiChannelChatRepository.m`
- `Source/Il2CppRuntimeBridge.m`
- `Source/MultiChannelChatSectionView.m`
- `Source/AdsControlLifecycle.m`
- `Tests/test_adscontrol_logic.py`

---

## 2. 5-Channel Mapping Matrix (`VoiceChannel.Type`, `TypeDefIndex: 5993`)

| Display Name | Enum Identifier | Numeric ID | Channel Patch / Handler | Color Setting | Audit Status |
|---|---|---:|---|---|---|
| **Village** | `VoiceChannel.Type.Public` | `2` | `ServerUpdatePublicChannelPatch` (`0x557C470`) | `clBoardPublic` (`0x98`) | `VERIFIED_BINARY` |
| **Werewolf** | `VoiceChannel.Type.Werewolves` | `3` | `UpdateWerewolfChannelPatch` (`0x557D8BC`) | `clBoardWerewolf` (`0x90`) | `VERIFIED_BINARY` |
| **Jailor** | `VoiceChannel.Type.InJail` | `4` | `UpdateInJailChannelPatch` (`0x557B894`) | `clBoardInJail` (`0xA0`) | `VERIFIED_BINARY` |
| **Moon Lady** | `VoiceChannel.Type.InBed` | `5` | `UpdateInBedChannelPatch` (`0x557B938`) | `clBoardInBed` (`0xA8`) | `VERIFIED_BINARY` |
| **Hell** | `VoiceChannel.Type.Hell` | `6` | `UpdateHellChannelPatch` (`0x557B7F0`) | `clBoardHell` (`0xB0`) | `VERIFIED_BINARY` |
| *(Non-5)* | `None` / `pwf` | `1` / `7` | Rejected as chat channel in `OnReceivedChatMessage` | — | `VERIFIED_BINARY` |

---

## 3. Method Mapping Matrix (Verified via `il2cpp_methods.csv`, `script.json` & ARM64 Disassembly)

| Class | Method | MethodDefIdx | Token | Params | Generic | RVA | ARM64 Prologue (`UnityFramework`) | Status |
|---|---|---:|---|---:|---|---|---|---|
| `InGameChatLogController` | `SwitchChannelOnServerRequest` | `17357` | `0x060043ce` | `1` | `False` | `0x55E9DC8` | `sub sp, sp, #0x60 \| stp x24, x23, [sp, #0x20]` | `VERIFIED_BINARY` |
| `InGameChatLogController` | `OnReceivedChatMessage` | `17358` | `0x060043cf` | `1` | `False` | `0x55EA294` | `stp x24, x23, [sp, #-0x40]! \| stp x22, x21, [sp, #0x10]` | `VERIFIED_BINARY` |
| `InGameChatLogController` | `AddChatLogInGame` | `17366` | `0x060043d7` | `1` | `False` | `0x55EAB1C` | `stp x22, x21, [sp, #-0x30]! \| stp x20, x19, [sp, #0x10]` | `VERIFIED_BINARY` |
| `InGameChatLogController` | `GetChannelIconName` | `17411` | `0x06004404` | `1` | `False` | `0x55EA06C` | `stp x20, x19, [sp, #-0x20]! \| stp x29, x30, [sp, #0x10]` | `VERIFIED_BINARY` |
| `InGameChatLogController` | `Reload` | `17392` | `0x060043f1` | `0` | `False` | `0x55EC0E0` | `stp x20, x19, [sp, #-0x20]! \| stp x29, x30, [sp, #0x10]` | `VERIFIED_BINARY` |
| `InGameChatLogController` | `Awake` | `17352` | `0x060043c9` | `0` | `False` | `0x55E8F88` | `stp x24, x23, [sp, #-0x40]! \| stp x22, x21, [sp, #0x10]` | `VERIFIED_BINARY` |
| `InGameChatLogController` | `InitData` | `17390` | `0x060043ef` | `0` | `False` | `0x55ECAD8` | `stp d9, d8, [sp, #-0x30]! \| stp x20, x19, [sp, #0x10]` | `VERIFIED_BINARY` |
| `GameMiscController` | `OnSendChatMessageClicked` | `16719` | `0x06004150` | `1` | `False` | `0x55B72AC` | `stp x24, x23, [sp, #-0x40]! \| stp x22, x21, [sp, #0x10]` | `VERIFIED_BINARY` |
| `RealTimeManagerPortal` | `ResponseChatMessage` | `15891` | `0x06003e14` | `1` | `False` | `0x557DD78` | `stp x24, x23, [sp, #-0x40]! \| stp x22, x21, [sp, #0x10]` | `VERIFIED_BINARY` |
| `RealTimeManagerPortal` | `CreateMessageLog` | `15892` | `0x06003e15` | `1` | `False` | `0x557DE58` | `stp x24, x23, [sp, #-0x40]! \| stp x22, x21, [sp, #0x10]` | `VERIFIED_BINARY` |
| `RealTimeManagerPortal` | `SendChatMessage` | `15907` | `0x06003e24` | `1` | `False` | `0x557E944` | `stp x22, x21, [sp, #-0x30]! \| stp x20, x19, [sp, #0x10]` | `VERIFIED_BINARY` |
| `InGameEventManager` | `OnReceivedSwitchChannelPacket` | `17654` | `0x060044f7` | `1` | `False` | `0x55FC774` | `stp x22, x21, [sp, #-0x30]! \| stp x20, x19, [sp, #0x10]` | `VERIFIED_BINARY` |
| `InGameEventManager` | `OnReceivedChatMessagePacket` | `17671` | `0x06004508` | `1` | `False` | `0x55FCED4` | `stp x22, x21, [sp, #-0x30]! \| stp x20, x19, [sp, #0x10]` | `VERIFIED_BINARY` |
| `InGameEventManager` | `OnSendChatMessageClicked` | `17668` | `0x06004505` | `1` | `False` | `0x55FCE50` | `ldr x0, [x0, #0x128] \| cbz x0, #0x55fce60` | `VERIFIED_BINARY` |
| `InGameEventManager` | `OnRequestSendChatInGame` | `17674` | `0x0600450b` | `1` | `False` | `0x55FCF9C` | `ldr x0, [x0, #0x110] \| cbz x0, #0x55fcfac` | `VERIFIED_BINARY` |
| `MessageLogViewData` | `Add` (`MessageLogInGame`) | `4699`/`4702` | `0x0600125c` | `1` | `False` | `0x51F2804` | `stp x22, x21, [sp, #-0x30]! \| stp x20, x19, [sp, #0x10]` | `VERIFIED_BINARY` |
| `MessageLogInGame` | `.ctor` | `17351` | `0x060043c8` | `0` | `False` | `0x55E8F80` | `mov x1, #0 \| b #0x51f2c70` | `VERIFIED_BINARY` |
| `InGameDataAdmin` | `get_realtimeConnectionState` | `17525` | `0x06004476` | `0` | `False` | `0x55F3B84` | `ldr w0, [x0, #0x178] \| ret` | `VERIFIED_BINARY` |

---

## 4. Field Offset Verification Matrix

| Declaring Type | Field | FieldIdx | Token | Offset | Kind / Layout | Status |
|---|---|---:|---|---:|---|---|
| `InGameChatLogController` | `_lsMessageViewData` | `21854` | `0x0400555f` | `0x70` | Managed `List<MessageLogViewData>` ref | `VERIFIED_BINARY` |
| `InGameChatLogController` | `_enhancedScroller` | `21846` | `0x04005557` | `0x30` | Managed `EnhancedScroller` ref | `VERIFIED_BINARY` |
| `InGameChatLogController` | `_ingameDataAdmin` | `21891` | `0x04005584` | `0x188` | Managed `InGameDataAdmin` ref | `VERIFIED_BINARY` |
| `InGameChatLogController` | `_currentScrollFactor` | `21915` | `0x0400559c` | `0x23C` | Value type `float` (4B) | `VERIFIED_BINARY` |
| `InGameChatLogController` | `_isDirty` | `21896` | `0x04005589` | `0x1B0` | Value type `bool` (1B) | `VERIFIED_BINARY` |
| `InGameDataAdmin` | `channelChatJoined` | `22077` | `0x0400563e` | `0x108` | Value type `VoiceChannel.Type` (`int32`, 4B) | `VERIFIED_BINARY` |
| `MessageLogViewData` | `_lsMessage` | `6613` | `0x040019d6` | `0x20` | Managed `List<MessageLogInGame>` ref | `VERIFIED_BINARY` |
| `MessageLogViewData` | `_type` | `6614` | `0x040019d7` | `0x28` | Value type `InGameLogChatType` (`int32`, 4B) | `VERIFIED_BINARY` |
| `MessageLogInGame` | `chanel` | `21839` | `0x04005550` | `0x88` | Value type `VoiceChannel.Type` (`int32`, 4B) | `VERIFIED_BINARY` |
| `MessageLogInGame` | `timestamp` | `21841` | `0x04005552` | `0x90` | Value type `Int64` (8B) | `VERIFIED_BINARY` |
| `MessageLogInGame` | `seatIdx` | `21834` | `0x0400554b` | `0x7C` | Value type `Int32` (4B) | `VERIFIED_BINARY` |
| `MessageLogInGame` | `typeChatLog` | `21840` | `0x04005551` | `0x8C` | Value type `InGameLogChatType` (`int32`, 4B) | `VERIFIED_BINARY` |
| `MessageLogBase` | `id`, `playerId`, `message`, `content`, `displayName`, `displayNameToShow` | `6630–6635` | `0x040019e7–ec` | `0x20–0x48` | Managed `System.String` refs | `VERIFIED_BINARY` |

---

## 5. Findings & Fixes Applied

| ID | Area | Finding / Root Cause | Impact | Fix Applied (`1aad050`) |
|---|---|---|---|---|
| **F-01** | `MultiChannelChatModels.m` | `isChannelEnabled:` mapped `None (1)` and `pwf (7)` directly to `villageEnabled`, which would include `pwf` user messages under Village. | Medium | `isChannelEnabled:` now returns `NO` for `None (1)` and `pwf (7)`. Added `shouldDisplayMessage:` to preserve only system/stage/death/revive rows (`typeChatLog` `3..9` with `channel` `0`/`1`) when Village is ON. |
| **F-02** | `MultiChannelChatModels.m` | `messageKey` omitted `playerId` and `occurrenceIndex`, risking collision for `id`-less messages with identical text & missing/same timestamp (`ts == 0`). | High | Added `playerId` (`pid:%@`) and `occurrenceIndex` (`occ:%lu`) to `messageKey`; `Il2CppRuntimeBridge` computes per-snapshot `occurrenceCounts`. |
| **F-03** | `Il2CppRuntimeBridge.m` | `trackedChatRowHandles` did not track `InGameChatLogController` or `_lsMessageViewData` pointer identity across fast match transitions/recreates. | High | Added `trackedChatControllerPtr` & `trackedChatListPtr`; pointer change triggers immediate `clearTrackedChatHandles`. |
| **F-04** | `Il2CppRuntimeBridge.m` | On reconnect (`OnReceiveChatRecords`), new `MessageLogViewData` instances with matching `rowKey` kept the old `GCHandle` target. | Medium | Refreshes `GCHandle` (frees old handle, pins new `rowObj`) whenever `p_gchandle_get_target != rowObj`. |
| **F-05** | `AdsControlLifecycle.m` & `SectionView` | Sync timer remained active in background; `onStateUpdated` block wasn't cleared on view `dealloc`. | Low/Medium | Added `UIApplicationDidEnterBackgroundNotification` handler (`stopLiveSync`) + resume on active; cleared `self.manager.onStateUpdated = nil` in `dealloc`. |

---

## 6. Verification & Build Summary

- **Static Audit:** `VERIFIED_STATIC` (`STATIC_AUDIT files=64 checks=285 errors=0`)
- **Unit & Forensic Tests:** `VERIFIED_TEST` (`Ran 46 tests in 0.026s — OK`, covering `TestAdsControlLogic`, `TestHiddenRolesModule`, `TestIl2CppForensicValidation`, `TestMultiChannelChatViewer`, `TestMultiChannelChatForensicAudit`, `TestShowAllPlayerRolesCardDisplay`)
- **ARM64 Build:** `VERIFIED_STATIC` — Commit `1aad050fdc3ca50d67f34f65059b9fc8552b5235`, GitHub Actions Run `48254219387` (`completed` / `success`), Artifact `16260661160` (`AdsControl-iOS-ARM64-Theos`, `312,506` bytes).
- **Physical Device / Live Runtime:** `PHYSICAL_DEVICE_VERIFICATION = BLOCKED` (requires physical iPhone installation & authorized Wolvesville match).
