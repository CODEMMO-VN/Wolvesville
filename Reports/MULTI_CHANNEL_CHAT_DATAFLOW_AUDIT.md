# MULTI-CHANNEL CHAT DATAFLOW AUDIT REPORT

**Channel Enum (`VoiceChannel.Type`, `TypeDefIndex: 5993`):**
- `Village` (`Public = 2`), `Werewolf` (`Werewolves = 3`), `Jailor` (`InJail = 4`), `Moon Lady` (`InBed = 5`), `Hell` (`Hell = 6`).
- `None = 1` and `pwf = 7` remain isolated (`isChannelEnabled:` returns `NO`; `shouldDisplayMessage:` preserves only system/stage notices `typeChatLog 3..9` with `channel 0/1` when Village is ON).

## 1. Dataflow Trace
`RealTimeManagerPortal.ResponseChatMessage` (`0x557DD78`) → `CreateMessageLog` (`0x557DE58`) → `InGameChatLogController.OnReceivedChatMessage` (`0x55EA294`) → `InGameChatLogController._lsMessageViewData` (`+0x70`) → `Il2CppRuntimeBridge.captureLiveChatSnapshotWithAllowedChannelMask:` → `MultiChannelChatRepository.ingestMessages:` → `MultiChannelChatFilterPolicy` (`Active Channel Lock` via `InGameDataAdmin.channelChatJoined` `+0x108`) → `InGameChatLogController.Reload()` (`0x55EC0E0`, guarded for `stage >= 3 && stage <= 7` and UI readiness).

## 2. Audit Conclusions
- **Source & Filter Logic:** `VERIFIED_SOURCE` / `VERIFIED_TEST` (repository preserves source records, deduplicates via `messageId` or `ch|seat|pid|ts|type|occ|txt`, locks `channelChatJoined`).
- **64-bit GCHandle Fix:** `VERIFIED_BINARY` / `FIXED` (`8cad5e6` resolved `EXC_BAD_ACCESS` at `UnityFramework + 0x78a978`).
- **Live Secondary-Channel Messages:** `NO_AUTHORIZED_DATA` / `BLOCKED` on physical device (client only displays channels the server authorizes and delivers to the client).
