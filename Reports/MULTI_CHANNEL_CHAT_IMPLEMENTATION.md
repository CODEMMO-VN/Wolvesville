# MULTI-CHANNEL CHAT VIEWER — IMPLEMENTATION & VERIFICATION REPORT

**Target Game:** Wolvesville (`com.Heallios.WerewolvesVoiceOnline`, v`5.40.1196`, ARM64 `UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, IL2CPP Metadata v31)  
**Baseline Commit:** `5f4b974b1132c41a10336e31d66c420c1d6bf412`  
**Implementation Commit:** `70efd339ea4f8308d58d5576069b44d9696562de` (`main`)  
**CI Build ID:** GitHub Actions Run `48253353815` (`completed` / `success`)  
**CI Artifact ID:** `16258489411` (`AdsControl-iOS-ARM64-Theos`, `310,405` bytes)  

---

## 1. Files Read, Created, and Modified

### Files Read
- `Reports/CHAT_CHANNEL_RECONNAISSANCE.md`
- `Makefile`
- `Source/AdsControlPanel.h`, `Source/AdsControlPanel.m`
- `Source/AdsControlLifecycle.m`
- `Source/AdsControlEntry.mm`
- `Source/Il2CppRuntimeBridge.h`, `Source/Il2CppRuntimeBridge.m`
- `Source/MiscManager.h`, `Source/MiscSectionView.h`, `Source/MiscSectionView.m`
- `Tests/static_audit.py`, `Tests/test_adscontrol_logic.py`
- `.github/workflows/build-ios-adscontrol.yml`
- `C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\thorough-coder\SKILL.md`
- `C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\verify-changes\SKILL.md`

### Files Created
- `Source/MultiChannelChatModels.h` & `Source/MultiChannelChatModels.m`
- `Source/MultiChannelChatRepository.h` & `Source/MultiChannelChatRepository.m`
- `Source/MultiChannelChatManager.h` & `Source/MultiChannelChatManager.m`
- `Source/MultiChannelChatSectionView.h` & `Source/MultiChannelChatSectionView.m`
- `Reports/MULTI_CHANNEL_CHAT_IMPLEMENTATION.md`

### Files Modified
- `Source/Il2CppRuntimeBridge.h` & `Source/Il2CppRuntimeBridge.m`
- `Source/AdsControlPanel.h` & `Source/AdsControlPanel.m`
- `Source/AdsControlLifecycle.m`
- `Makefile`
- `Tests/test_adscontrol_logic.py`

---

## 2. Architecture & Channel Mapping

The implementation is modular and keeps all business logic out of `AdsControlPanel.m`:

1. **`MultiChannelChatModels`** (`MultiChannelChatModels.h/.m`):
   - `MultiChannelChatChannel` mirrors `VoiceChannel.Type` (`TypeDefIndex: 5993`) directly:
     - `Village` → `MultiChannelChatChannelPublic = 2` (`VoiceChannel.Type.Public`)
     - `Werewolf` → `MultiChannelChatChannelWerewolves = 3` (`VoiceChannel.Type.Werewolves`)
     - `Jailor` → `MultiChannelChatChannelInJail = 4` (`VoiceChannel.Type.InJail`)
     - `Moon Lady` → `MultiChannelChatChannelInBed = 5` (`VoiceChannel.Type.InBed`)
     - `Hell` → `MultiChannelChatChannelHell = 6` (`VoiceChannel.Type.Hell`)
     - System/PWF compatibility: `None = 1`, `pwf = 7` follow `Village` main-chat visibility so stage/system notices are preserved.
   - `MultiChannelChatFilterPolicy` defaults to `Village = ON`, `Werewolf = OFF`, `Jailor = OFF`, `Moon Lady = OFF`, `Hell = OFF` and supports multi-select toggling, `All ON`, and `Reset`.
   - `MultiChannelChatMessage` preserves original `messageId`, `playerId`, `senderName`, `seatIndex`, `channel` (`MessageLogInGame.chanel`), `logChatType`, `stage`, `timestamp`, `content`, and `isDead` without mutating source values.

2. **`MultiChannelChatRepository`** (`MultiChannelChatRepository.h/.m`):
   - Source-preserving, deduplicated (`messageKey = id:<id>|ch:<channel>` or `ch|seat|ts|type|txt`), timestamp-ordered message store per match.
   - Rejects unauthorized (`isAuthorizedSource == NO`) or invalid-channel records.
   - Tracks per-channel observed counts and data status (`NO_AUTHORIZED_DATA` vs `AUTHORIZED_LIVE_DATA`).

3. **`Il2CppRuntimeBridge`** (`Il2CppRuntimeBridge.h/.m`):
   - Added `Il2CppLiveChatSnapshot` and `captureLiveChatSnapshotWithAllowedChannelMask:applyFilter:` running synchronously on the main thread.
   - Reads `InGameChatLogController._lsMessageViewData` (`List<MessageLogViewData>`) → `MessageLogViewData._lsMessage` (`List<MessageLogInGame>`) and `InGameDataAdmin.channelChatJoined`.
   - Uses `il2cpp_gchandle_new` / `il2cpp_gchandle_get_target` / `il2cpp_gchandle_free` to retain `MessageLogViewData` managed references safely when rows are temporarily hidden by a filter, and restores them on toggle ON without mutating `MessageLogInGame.chanel`, `timestamp`, or sender fields, then invokes `InGameChatLogController.Reload()` (`0x55EC0E0`).
   - Frees all tracked `gchandle`s immediately when a match ends, `InGameChatLogController` becomes inactive, or lifecycle tears down.

4. **`MultiChannelChatManager`** (`MultiChannelChatManager.h/.m`):
   - Persists per-channel toggle state in `NSUserDefaults`.
   - Runs a 1.0s `dispatch_source_t` main-queue timer (weak `self`, no per-frame scan, no retain cycles) and triggers immediate sync on toggle change.

5. **`MultiChannelChatSectionView`** (`MultiChannelChatSectionView.h/.m`):
   - Embedded inside the existing **TEST** tab of `AdsControlPanel` (no second launcher, no emojis, uses `AdsOverlayTheme`).
   - Displays `Channel Type:` header, `All ON` / `Reset` buttons, 5 independent `UISwitch` toggles (`Village`, `Werewolf`, `Jailor`, `Moon Lady`, `Hell`), per-channel observed counts / `NO_AUTHORIZED_DATA`, and current `channelChatJoined`.

---

## 3. Message Receive & Filter Flow

- **Receive Flow (Client):**
  `RealTimeManagerPortal.ResponseChatMessage` (`0x557DD78`) → `CreateMessageLog` (`0x557DE58`) → `InGameEventManager.OnReceivedChatMessagePacket` (`0x55FCED4`) → `InGameChatLogController.OnReceivedChatMessage` (`0x55EA294`) → `AddChatLogInGame` (`0x55EAB1C`) → `InGameChatLogController._lsMessageViewData` (`+0x70`).
- **Filter & Aggregation Flow:**
  `MultiChannelChatManager.syncNow` → `Il2CppRuntimeBridge.captureLiveChatSnapshotWithAllowedChannelMask:applyFilter:` → reads `MessageLogInGame.chanel` (`+0x88`) → `MultiChannelChatRepository.ingestMessages:` → `MultiChannelChatFilterPolicy` check → if visible rows differ from allowed rows, updates `_lsMessageViewData` (`Clear` + `Add` from GC-pinned `MessageLogViewData` handles) and calls `InGameChatLogController.Reload()` (`0x55EC0E0`).

---

## 4. Channel Data & Verification Status Matrix

| Channel | Enum (`VoiceChannel.Type`) | Source & Filter Status | Live In-Game Data Status | Notes |
|---|---|---|---|---|
| **Village** | `Public = 2` | `VERIFIED_SOURCE` / `VERIFIED_STATIC` / `VERIFIED_TEST` | `NO_AUTHORIZED_DATA` (device test pending) | Default ON; main chat & system rows preserved |
| **Werewolf** | `Werewolves = 3` | `VERIFIED_SOURCE` / `VERIFIED_STATIC` / `VERIFIED_TEST` | `NO_AUTHORIZED_DATA` (device test pending) | Client only receives if server authorizes player in match |
| **Jailor** | `InJail = 4` | `VERIFIED_SOURCE` / `VERIFIED_STATIC` / `VERIFIED_TEST` | `NO_AUTHORIZED_DATA` (device test pending) | Client only receives if server authorizes player in match |
| **Moon Lady** | `InBed = 5` | `VERIFIED_SOURCE` / `VERIFIED_STATIC` / `VERIFIED_TEST` | `NO_AUTHORIZED_DATA` (device test pending) | Client only receives if server authorizes player in match |
| **Hell** | `Hell = 6` | `VERIFIED_SOURCE` / `VERIFIED_STATIC` / `VERIFIED_TEST` | `NO_AUTHORIZED_DATA` (device test pending) | Client only receives if server authorizes player in match |

---

## 5. Verification Results

| Check | Status | Details |
|---|---|---|
| **Static Audit** (`python Tests/static_audit.py`) | `VERIFIED_STATIC` | `STATIC_AUDIT files=64 checks=285 errors=0` |
| **Unit & Regression Tests** (`python Tests/test_adscontrol_logic.py`) | `VERIFIED_TEST` | `Ran 42 tests in 0.031s — OK` (includes all 22 Multi-Channel Chat scenarios: combinations, rapid toggling, identical-text cross-channel isolation, burst arrival, reconnect dedup, match reset, invalid channel/unauthorized rejection, 2,000-message perf, and source wiring) |
| **ARM64 CI Build** (`.github/workflows/build-ios-adscontrol.yml`) | `VERIFIED_STATIC` | Commit `70efd33`, Run `48253353815` (`success`), Artifact `16258489411` (`AdsControl-iOS-ARM64-Theos`, `310,405` bytes) |
| **Live Device / In-Game Verification** | `NO_AUTHORIZED_DATA` | Not yet executed on physical iPhone in an active authorized Wolvesville match |

---

## 6. Remaining Limitations

1. **Physical Device Runtime Verification:** Live `InGameChatLogController` filtering, `Reload()` visual rendering, and server-authorized message arrival for `Werewolves`, `InJail`, `InBed`, and `Hell` have not yet been executed on a physical iPhone (`VERIFIED_DEVICE` / `VERIFIED_RUNTIME` pending device run with artifact `16258489411`).
2. **Server Authorization Boundary:** The client never bypasses server permissions; non-Village channels only populate when the game server delivers authorized packets for that player's role/state in a match.
