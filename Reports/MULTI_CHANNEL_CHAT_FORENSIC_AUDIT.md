# MULTI-CHANNEL CHAT FORENSIC AUDIT

- **Code Commit:** `269b8c4412ccd560ea117610d6a05a94273b74cf`
- **CI Run / Artifact:** `48270542810` (`completed` / `success`) | `AdsControl-iOS-ARM64-Theos` (`16267071878`, `363552` bytes)

## 1. End-to-End Flow Audited
`RealTimeManagerPortal.ResponseChatMessage` (`0x557DD78`) -> `CreateMessageLog` (`0x557DE58`) -> `InGameEventManager.OnReceivedChatMessagePacket` (`0x55FCED4`) -> `InGameChatLogController.OnReceivedChatMessage` (`0x55EA294`) -> `_lsMessageViewData` (`+0x70`) -> `MessageLogViewData._lsMessage` (`+0x20`) -> `MessageLogInGame` (`TypeDefIndex: 4265`) -> `Il2CppRuntimeBridge.captureLiveChatSnapshotWithAllowedChannelMask:` -> `MultiChannelChatRepository` -> `MultiChannelChatFilterPolicy` -> `InGameChatLogController.Reload()` (`0x55EC0E0`).

## 2. Root Causes & Repairs
1. **Active Channel Lock persistence leak:** Fixed in `MultiChannelChatModels.h/.m` and `MultiChannelChatManager.m` (`rawToggleStateForChannel:` persisted separately from `lockedChannel`).
2. **`NOT_DELIVERED` vs parser/filter error distinction:** Updated `MultiChannelChatManager.m` (`syncNow`) to emit `NOT_DELIVERED` to `ToolkitDebugManager` when an active match receives `0` authorized messages for a channel, distinguishing server authorization boundaries from parser/repository/UI failures.

## 3. Verification
- `STATIC_PASS`: `python Tests/static_audit.py` -> `files=74 checks=335 errors=0`
- `UNIT_TEST_PASS` / `INTEGRATION_PASS`: `TestMultiChannelChatViewer`, `TestActiveChannelLock`, `TestMultiChannelChatForensicAudit`, `TestPrompt02MultiChannelChatAudit`, `TestThreeModuleForensicRepair.test_multi_channel_not_delivered_distinction_and_all_five_channels` (`61/61 ok`)
- `ARM64_BUILD_PASS`: Run `48270542810` / Artifact `16267071878`
- `DEVICE_RUNTIME_PASS`: `UNVERIFIED` (requires physical iPhone)
