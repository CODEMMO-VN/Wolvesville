# MULTI-CHANNEL CHAT — ACTIVE CHANNEL LOCK AUDIT & IMPLEMENTATION REPORT

**Target Binary:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, v`5.40.1196`, ARM64 `UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, IL2CPP Metadata v31)  
**Baseline Commit:** `1aad050fdc3ca50d67f34f65059b9fc8552b5235` (CI Run `48254219387`, Artifact `16260661160`)  
**Implementation Commit:** `05ecad89e394448e0f4182462e745c8e9b8aff6e` (`main`)  
**CI Build ID:** GitHub Actions Run `48254972990` (`completed` / `success`)  
**CI Artifact ID:** `16260856080` (`AdsControl-iOS-ARM64-Theos`, `315,015` bytes)  

---

## 1. Skills Read & Applied

- `thorough-coder` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\thorough-coder\SKILL.md`) — Read-before-edit, ripple-effect grep across Model/Manager/Repository/UI, post-edit verification.
- `verify-changes` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\verify-changes\SKILL.md`) — Evidence-based verification via unit/regression execution and ARM64 CI artifact validation.

---

## 2. Files Audited & Modified

### Files Audited
- `Source/MultiChannelChatModels.h`, `Source/MultiChannelChatModels.m`
- `Source/MultiChannelChatRepository.h`, `Source/MultiChannelChatRepository.m`
- `Source/MultiChannelChatManager.h`, `Source/MultiChannelChatManager.m`
- `Source/MultiChannelChatSectionView.h`, `Source/MultiChannelChatSectionView.m`
- `Source/Il2CppRuntimeBridge.h`, `Source/Il2CppRuntimeBridge.m`
- `Source/AdsControlLifecycle.m`, `Source/AdsControlPanel.m`
- `Tests/test_adscontrol_logic.py`

### Files Modified (`05ecad8`)
- `Source/MultiChannelChatModels.h`, `Source/MultiChannelChatModels.m`
- `Source/MultiChannelChatManager.h`, `Source/MultiChannelChatManager.m`
- `Source/MultiChannelChatSectionView.m`
- `Tests/test_adscontrol_logic.py`

---

## 3. Authoritative Source for Current Active Channel

| Component | Identifier / Field | Metadata / Binary Proof | Verification |
|---|---|---|---|
| **Active Channel Field** | `InGameDataAdmin.channelChatJoined` | Offset `+0x108`, FieldIdx `22077`, Token `0x0400563e`, type `VoiceChannel.Type` (`TypeDefIndex: 5993`) | `VERIFIED_BINARY` |
| **Server Switch Entry** | `RealTimeManagerPortal.OnReceivedSwitchChannelPacket` → `InGameEventManager.OnReceivedSwitchChannelPacket` (`0x55FC774`) | Calls `InGameChatLogController.SwitchChannelOnServerRequest` (`0x55E9DC8`) | `VERIFIED_BINARY` |
| **Writer Instruction** | `InGameChatLogController.SwitchChannelOnServerRequest` (`0x55E9DC8`) | `0x55e9f00: str w9, [x8, #0x108]` writes `VoiceChannel.Type` to `InGameDataAdmin.channelChatJoined` | `VERIFIED_BINARY` |
| **Sender Consumer** | `GameMiscController.OnSendChatMessageClicked` (`0x55B72AC`) | `0x55b7480: ldr w8, [x8, #0x108]` reads `channelChatJoined` into `MessageLogInGame.chanel` (`+0x88`) | `VERIFIED_BINARY` |

**Lockable Channel Values:** `Public = 2` (Village), `Werewolves = 3` (Werewolf), `InJail = 4` (Jailor), `InBed = 5` (Moon Lady), `Hell = 6` (Hell).  
**Non-Lockable / Unknown Values:** `<= 0`, `None = 1`, `pwf = 7`, `> 7` — never guessed or coerced to `Village`.

---

## 4. Audit Findings & Implementation

### Baseline Audit (`1aad050`)
- `Il2CppRuntimeBridge` already read `InGameDataAdmin.channelChatJoined` (`+0x108`), and `MultiChannelChatManager` stored it, **but Active Channel Lock was missing**: users could disable their current active channel via `UISwitch`, `setAllEnabled:NO`, or `resetToDefaults`.

### Active Channel Lock Implementation (`05ecad8`)
1. **`MultiChannelChatFilterPolicy` (`MultiChannelChatModels.h/.m`):**
   - Added `lockedChannel`, `+isLockableChannel:`, `-isChannelLocked:`, and `-updateLockedChannel:`.
   - `isChannelEnabled:` always returns `YES` for `lockedChannel`.
   - `setChannel:enabled:`, `setAllEnabled:`, `resetToDefaults`, `allowedChannelMask`, and `shouldDisplayMessage:` all enforce `lockedChannel` so neither UI, Manager, Repository, nor `Il2CppRuntimeBridge` can disable or filter out the active channel.
   - Secondary channels retain their user-chosen ON/OFF states across channel transitions; invalid/unknown/`None`/`pwf` channels clear `lockedChannel = 0` without guessing `Village`.
2. **`MultiChannelChatManager` (`MultiChannelChatManager.h/.m`):**
   - Added `activeLockedChannel` property.
   - `syncNow` updates `lockedChannel` from `snap.channelChatJoined` while `inMatch` (and unlocks on `!inMatch` or `clearSessionForReason:`); if `lockedChannel` changes and filtering is active, immediately re-applies the updated `allowedChannelMask` so newly active channel messages appear immediately.
   - `setChannel:enabled:` blocks attempts to turn OFF `lockedChannel`, logs the guard event, and refreshes UI state.
   - `channelStatusSummaryForChannel:` displays `LOCKED | <status>` on the active channel row (zero emojis, zero layout changes).
3. **`MultiChannelChatSectionView` (`MultiChannelChatSectionView.m`):**
   - `render` sets `sw.on = YES`, `sw.enabled = NO`, `sw.alpha = 0.85` for the locked channel and re-enables unlocked channels.
   - `handleChannelSwitchChanged:` snaps `sender` back to `YES` if locked and delegates to `MultiChannelChatManager`.

---

## 5. Verification Results

| Check | Status | Details |
|---|---|---|
| **Static Audit** (`python Tests/static_audit.py`) | `VERIFIED_STATIC` | `STATIC_AUDIT files=64 checks=285 errors=0` |
| **Unit & Regression Tests** (`python Tests/test_adscontrol_logic.py`) | `VERIFIED_TEST` | `Ran 49 tests in 0.023s — OK` (includes all 27 Active Channel Lock scenarios across Model, Manager, Repository, UI, invalid/unknown channels, reconnect, match end/new match) |
| **ARM64 CI Build** (`.github/workflows/build-ios-adscontrol.yml`) | `VERIFIED_STATIC` | Commit `05ecad8`, Run `48254972990` (`success`), Artifact `16260856080` (`AdsControl-iOS-ARM64-Theos`, `315,015` bytes) |
| **Physical Device / Live Runtime** | `BLOCKED` | Not yet executed on a physical iPhone in a live Wolvesville match (`VERIFIED_DEVICE` / `VERIFIED_RUNTIME` pending device run) |
