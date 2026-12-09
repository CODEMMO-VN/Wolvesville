# CHAT CHANNEL RECONNAISSANCE REPORT (RECON ONLY)

**Status:** RECON ONLY — **NO** source code, hook, UI, or patch modifications were made.  
**Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST`  
**Git Baseline:** `main` @ `5f4b974b1132c41a10336e31d66c420c1d6bf412`  
**Target IPA:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, v`5.40.1196`)  
**Binary & Metadata:** ARM64 `UnityFramework` (UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, `cryptid = 0`), IL2CPP Metadata v31 (`Perfare/Il2CppDumper v6.7.46`)  
**Evidence Sources:** `dump/tool_based_il2cpp/dump.cs`, `dump/tool_based_il2cpp/stringliteral.json`, `dump/tool_based_il2cpp/script.json`, and direct ARM64 Capstone `5.0.7` disassembly of `UnityFramework`.

---

## 1. Executive Summary

1. **The 5 channels in the reference image DO exist in the game's runtime enum `VoiceChannel.Type` (`TypeDefIndex: 5993`)**, alongside `None = 1` and `pwf = 7`:
   - `Village` → `VoiceChannel.Type.Public = 2`
   - `Werewolf` → `VoiceChannel.Type.Werewolves = 3`
   - `Jailor` → `VoiceChannel.Type.InJail = 4`
   - `Moon Lady` → `VoiceChannel.Type.InBed = 5`
   - `Hell` → `VoiceChannel.Type.Hell = 6`
2. **The `"Channel Type:"` radio-button UI shown in the reference image does NOT exist in the game binary.** `stringliteral.json` contains zero occurrences of `"Channel Type:"`, `"Moon Lady"` (as a UI radio option), or `"Jailor"` (the game uses `"Jailer"` internally, e.g. `JailerShoot`). The reference image is an external/mod menu UI concept.
3. **In the original game, channel selection is server-driven, NOT user-selectable via a channel picker:**
   - The server sends a switch-channel packet (`RealTimeManagerPortal.OnReceivedSwitchChannelPacket`), which calls `InGameEventManager.OnReceivedSwitchChannelPacket(int)` (`0x55FC774`) → `InGameChatLogController.SwitchChannelOnServerRequest(VoiceChannel.Type)` (`0x55E9DC8`), writing `InGameDataAdmin.channelChatJoined` (`+0x108`).
   - All sent and received messages carry `chanel` (`VoiceChannel.Type`), but **all chat messages are stored in a single unified list (`InGameChatLogController._lsMessageViewData`, `+0x70`)** and rendered in one `EnhancedScroller` (`_enhancedScroller`, `+0x30`), styled by channel color (`ChatInGameColorSetting.clBoard*`) and icon (`GetChannelIconName`).

---

## 2. Inventory of Chat & Channel Components

| Component | Type | `TypeDefIndex` | Key Fields / Values | Key Methods / RVAs |
|---|---|---|---|---|
| `VoiceChannel.Type` | `enum` | `5993` | `None=1`, `Public=2`, `Werewolves=3`, `InJail=4`, `InBed=5`, `Hell=6`, `pwf=7` | — |
| `InGameLogChatType` | `enum` | `4264` | `me=1`, `other=2`, `system=3`, `info=4`, `welcomeChanel=5`, `stage=6`, `showRole=7`, `announceDeath=8`, `announceRevive=9`, `meSnitching=10` | — |
| `ClientOpCode` | `enum` | `5976` | `ActionSendMessage=13` (`0xD`), `ServerSendMessage=17` | — |
| `RealtimeServerPortal.EventName` | `class` | `1658` | `SHOW_MESSAGE="ActionSendMessage"`, `UPDATE_PUBLIC_DATA="UpdatePublicData"`, `UPDATE_WEREWOLF_DATA="UpdateWerewolfData"`, `UPDATE_HELL_DATA="UpdateHellData"`, `UPDATE_JAIL_DATA="UpdateJailData"`, `UPDATE_BED_DATA="UpdateBedData"` | `GetEventDataType` (`0x525FC80`) |
| `RealtimeServerPortal` | `MonoBehaviour` | `1706` | `_hubService` (`0x20`), `_realtimeManagerPortal` (`0x30`) | `SendRealTimeRequest` (`0x52614EC`) |
| `RealTimeManagerPortal` | `MonoBehaviour` | `4023` | `OnReceivedSwitchChannelPacket` (`0xE0`), `OnReceivedChatMessagePacket` (`0x138`) | `UpdateHellChannelPatch` (`0x557B7F0`), `UpdateInJailChannelPatch` (`0x557B894`), `UpdateInBedChannelPatch` (`0x557B938`), `ServerUpdatePublicChannelPatch` (`0x557C470`), `UpdateWerewolfChannelPatch` (`0x557D8BC`), `ResponseChatMessage` (`0x557DD78`), `CreateMessageLog` (`0x557DE58`), `SendChatMessage` (`0x557E944`) |
| `InGameDataAdmin` | `SingletonMono` | `4293` | `channelVoiceJoined` (`0x104`, `VoiceChannel.Type`), `channelChatJoined` (`0x108`, `VoiceChannel.Type`), `LsHistory` (`0x160`, `List<StageRecord>`) | `get_realtimeConnectionState` (`0x55F3B84`) |
| `InGameEventManager` | `SingletonMono` | `4325` | Links UI, `GameMiscController`, and `RealTimeManagerPortal` | `OnReceivedSwitchChannelPacket` (`0x55FC774`), `OnSendChatMessageClicked` (`0x55FCE50`), `OnReceivedChatMessagePacket` (`0x55FCED4`), `OnShowChatMessageLog` (`0x55FCF80`), `OnRequestSendChatInGame` (`0x55FCF9C`) |
| `GameMiscController` | `MonoBehaviour` | `4135` | `OnShowChatMessageLog` (`0x100`), `OnRequestSendChatInGame` (`0x118`) | `OnSendChatMessageClicked` (`0x55B72AC`) |
| `InGameChatLogController` | `MonoBehaviour` | `4280` | `_enhancedScroller` (`0x30`), `_lsMessageViewData` (`0x70`), `_ingameDataAdmin` (`0x188`), `_chatInGameColorSetting` | `SwitchChannelOnServerRequest` (`0x55E9DC8`), `GetChannelIconName` (`0x55EA06C`), `OnReceivedChatMessage` (`0x55EA294`), `AddChatLogInGame` (`0x55EAB1C`), `AddNewMessage` (`0x55EB6D0`), `OnReceiveChatRecords` (`0x55EBCB4`), `SendChatClick` (`0x55EC834`) |
| `MessageLogInGame` | `MessageLogBase` | `4265` | `seatIdx` (`0x7C`), `isDead` (`0x80`), `isHideSeat` (`0x81`), `isSoulBroadcast` (`0x82`), `stage` (`0x84`, `TimeSystem.Stage`), `chanel` (`0x88`, `VoiceChannel.Type`), `typeChatLog` (`0x8C`, `InGameLogChatType`), `timestamp` (`0x90`), `blockRevealKey` (`0x98`) | `.ctor` (`0x55E8F80`) |
| `InGameChatMessageData` | `class` | `5979` | `message` (`0x10`), `seatIdx` (`0x18`), `isDead` (`0x1C`), `isHideSeat` (`0x20`), `stage` (`0x24`), `chanel` (`0x28`), `timestamp` (`0x30`), `snitchingStatus` (`0x38`), `afkWarningStatus` (`0x3C`), `chatWarnReason` (`0x40`) | `.ctor` (`0x58113A4`) |
| `ChatLogRecord` | `class` | `5953` | `stage` (`0x10`), `iteration` (`0x14`), `channel` (`0x18`, `VoiceChannel.Type`), `playerId` (`0x20`), `content` (`0x28`, `InGameChatMessageData`) | `.ctor` (`0x5810DE4`) |
| `MessageLogViewData` | `class` | `1280` | `_lsMessage` (`0x20`, `List<MessageLogInGame>`), `_type` (`0x28`, `InGameLogChatType`) | `Add` (`0x51F25AC`) |
| `LogMessageInGameRow` | `BaseCollectionRow` | `1273` | `_currentInGameMessageLog` (`0x118`) | `SetChatLogData` (`0x51ED268`), `SetupMeOrOtherChat` (`0x51ED370`), `SetupWelcomeToChannelChat` (`0x51ED86C`), `UpdateChatPanelSprite` (`0x51EF2F8`) |
| `ChatInGameColorSetting` | `class` | `1125` | `clBoardWerewolf` (`0x90`), `clBoardPublic` (`0x98`), `clBoardInJail` (`0xA0`), `clBoardInBed` (`0xA8`), `clBoardHell` (`0xB0`) | — |
| Channel Patch DTOs | `ChannelData` | `5937–5946` | `HellData` (`5937`), `InBedData` (`5938`), `InJailData` (`5939`), `WerewolfData`, `PublicData` (`5945`) | Each carries `micData` (`MicData`) |

---

## 3. Verification of the 5 Reference Channels

| Reference Label | Exists in Source? | Exact Enum Identifier | Numeric ID | Channel Patch / Event | Color Setting Field | Usage / Condition Notes |
|---|---|---|---|---|---|---|
| **Village** | **YES** (named `Public`) | `VoiceChannel.Type.Public` | `2` | `UpdatePublicData` → `ServerUpdatePublicChannelPatch` (`0x557C470`) | `clBoardPublic` (`0x98`) | Default public village channel; `OnReceivedChatMessage` checks local player dead state (`[player+0x385]`) and stage (`End=8`). |
| **Werewolf** | **YES** (named `Werewolves`) | `VoiceChannel.Type.Werewolves` | `3` | `UpdateWerewolfData` → `UpdateWerewolfChannelPatch` (`0x557D8BC`) | `clBoardWerewolf` (`0x90`) | Werewolf night channel; `OnReceivedChatMessage` (`0x55EA530`) rejects/logs error if `stage == Day (5)`. |
| **Jailor** | **YES** (named `InJail`) | `VoiceChannel.Type.InJail` | `4` | `UpdateJailData` → `UpdateInJailChannelPatch` (`0x557B894`) | `clBoardInJail` (`0xA0`) | Jailer + imprisoned player night channel; `OnReceivedChatMessage` (`0x55EA55C`) logs error if `stage == Day (5)`. |
| **Moon Lady** | **YES** (named `InBed`) | `VoiceChannel.Type.InBed` | `5` | `UpdateBedData` → `UpdateInBedChannelPatch` (`0x557B938`) | `clBoardInBed` (`0xA8`) | Moon Lady + slept-with player night channel; `OnReceivedChatMessage` (`0x55EA588`) logs error if `stage == Day (5)`. |
| **Hell** | **YES** | `VoiceChannel.Type.Hell` | `6` | `UpdateHellData` → `UpdateHellChannelPatch` (`0x557B7F0`) | `clBoardHell` (`0xB0`) | Dead players / Medium night channel; `OnReceivedChatMessage` (`0x55EA4F0`) logs error if `stage == Day (5)`. |

> **Other `VoiceChannel.Type` values in metadata:** `None = 1`, `pwf = 7` (Play With Friends).

---

## 4. End-to-End Chat Flow Trace

| Step | Question | Finding / Status | Exact Class, Method & Offset/RVA |
|---|---|---|---|
| 1 | Where is chat UI initialized? | **VERIFIED** | `InGameChatLogController.Awake()` (`0x55E8F88`) & `InitData()` (`0x55ECAD8`) |
| 2 | Where is Channel Type determined? | **VERIFIED** | `VoiceChannel.Type` (`TypeDefIndex: 5993`) assigned by server via `OnReceivedSwitchChannelPacket` |
| 3 | How does user select channel in UI? | **NOT_FOUND** | No channel-selection UI or radio group exists in `InGameChatLogController` or `stringliteral.json`; switching is server-initiated |
| 4 | Where is Selected Channel stored? | **VERIFIED** | `InGameDataAdmin.channelChatJoined` (`+0x108`, `VoiceChannel.Type`); updated by `InGameChatLogController.SwitchChannelOnServerRequest` (`0x55E9DC8`, `str w9, [x8, #0x108]`) |
| 5 | How is channel attached on send? | **VERIFIED** | `GameMiscController.OnSendChatMessageClicked` (`0x55B72AC`) reads `_ingameDataAdmin.channelChatJoined` (`+0x108`) and writes `MessageLogInGame.chanel` (`+0x88`); `RealTimeManagerPortal.SendChatMessage` (`0x557E944`) copies it to `InGameChatMessageData.chanel` (`+0x28`) |
| 6 | Where is the send request routed? | **VERIFIED** | `InGameChatLogController.OnSendChatMessageClicked` → `InGameEventManager.OnSendChatMessageClicked` (`0x55FCE50`) → `GameMiscController.OnSendChatMessageClicked` (`0x55B72AC`) → `InGameEventManager.OnRequestSendChatInGame` (`0x55FCF9C`) → `RealTimeManagerPortal.SendChatMessage` (`0x557E944`) → `RealtimeServerPortal.SendRealTimeRequest(ClientOpCode.ActionSendMessage=13, data)` (`0x52614EC`) |
| 7 | How does server handle/classify channel? | **PARTIALLY_VERIFIED** (server binary not in IPA) | Client transmits `InGameChatMessageData.chanel` on `ClientOpCode.ActionSendMessage` (`13`). Server broadcasts `EventName.SHOW_MESSAGE` (`"ActionSendMessage"`) back to authorized channel members and pushes `Update*Data` / switch-channel packets |
| 8 | Which method receives messages? | **VERIFIED** | `RealTimeManagerPortal.ResponseChatMessage(InGameChatMessageData)` (`0x557DD78`) → `CreateMessageLog` (`0x557DE58`) → `OnReceivedChatMessagePacket` (`0x138`) → `InGameEventManager.OnReceivedChatMessagePacket` (`0x55FCED4`) → `InGameChatLogController.OnReceivedChatMessage` (`0x55EA294`) |
| 9 | How does client identify message channel? | **VERIFIED** | `CreateMessageLog` (`0x557DE58`) converts `InGameChatMessageData.chanel` (`+0x28`) via `Enum.ToObject(typeof(VoiceChannel.Type), ...)` into `MessageLogInGame.chanel` (`+0x88`); `OnReceivedChatMessage` switches on `chanel` (`2..6`) |
| 10 | How does UI filter and display messages? | **VERIFIED** | **No per-channel tab filtering.** `AddChatLogInGame` (`0x55EAB1C`) appends to the single `_lsMessageViewData` (`+0x70`) rendered by `_enhancedScroller` (`+0x30`) via `LogMessageInGameRow.SetChatLogData` (`0x51ED268`), using `ChatInGameColorSetting.clBoard*` & `GetChannelIconName` (`0x55EA06C`) |
| 11 | Where is channel history stored? | **VERIFIED** | Unified client list: `InGameChatLogController._lsMessageViewData` (`+0x70`, `List<MessageLogViewData>`). Reconnect recovery uses `ChatRecoverSignal` (`lsMessage`, `TypeDefIndex: 750`) / `ChatLogRecord` (`channel`, `TypeDefIndex: 5953`) via `OnReceiveChatRecords` (`0x55EBCB4`) |

---

## 5. Channel Separation Architecture Classification

Based on binary and metadata inspection, the current game architecture is:

- **UI Separation:** **NONE** (no channel-picker tabs or `"Channel Type:"` radio buttons; only per-row visual color/icon badges inside one shared chat scroller).
- **Client-side Separation:** **METADATA / STYLING ONLY** — `MessageLogInGame.chanel` (`VoiceChannel.Type`) and `InGameDataAdmin.channelChatJoined` exist, and `OnReceivedChatMessage` validates stage compatibility (`2..6`), **but all messages merge into one `_lsMessageViewData` list** without separate per-channel histories.
- **Server-side Separation:** **AUTHORITATIVE** — the server dictates `channelChatJoined` via switch-channel packets and routes `ClientOpCode.ActionSendMessage` (`13`) / `EventName.SHOW_MESSAGE` (`"ActionSendMessage"`) according to server-side match/role/channel membership.
