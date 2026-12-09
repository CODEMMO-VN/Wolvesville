# FINAL RUNTIME DIAGNOSTICS & DEVICE CHECKLIST — WOLVESVILLE TOOLKIT

- **Target Commit:** `c2ba8b031b9754d86ac70f3ab93a7f21a3c0c3ea`
- **CI Artifact:** `AdsControl-iOS-ARM64-Theos` (Artifact ID `16263513937`, Run `48265291374`)
- **Device Status:** `BLOCKED` (no physical iPhone connected in this workspace)

---

## 1. Crash & Safety Controls Implemented

1. **Main-thread & IL2CPP Thread Attachment (`Il2CppRuntimeBridge.m`):** All IL2CPP invocations run via `runOnMainThreadSync:` with `il2cpp_thread_attach` guard.
2. **Unity Object Liveness (`isUnityObjectAlive:`):** Inspects `UnityEngine.Object.m_CachedPtr != NULL` before reading fields or calling methods.
3. **Match Entry / RolePick Crash Guard:** Defers `InGameChatLogController.Reload()` and `PlayerController` card badge mutation during `Waiting(1)`, `RolePick(2)`, and `End(8,10)` until `stage >= 3 && stage <= 7` with `_enhancedScroller`, `_rectChatCanvas`, `_txtCheckTextSize` alive.
4. **64-bit `uintptr_t` GCHandle Tracking:** `trackedChatRowHandles` pins rows with `il2cpp_gchandle_new(..., false)` using `uintptr_t` (`unsignedLongLongValue`) and frees handles on `clearTrackedChatHandles` (`Match Ended`, `App Backgrounded`, `Dealloc`).
5. **Lifecycle & Timer Cleanup:** `AdsControlLifecycle` removes observers in `dealloc`, stops `miscManager`, pauses/resumes `ShowAllPlayerRolesController` and `MultiChannelChatManager` timers on background/foreground.

---

## 2. Diagnostic Log Format (`AdsDiagnosticLogger` — 60-entry ring buffer)

- `[HH:mm:ss] [ATTACH]` — Overlay window attachment
- `[HH:mm:ss] [ADS]` — Entitlement & Ads SDK diagnostics (`DataAdmin`, `AdsManager`, `IsAllowShowInterstitialAds`, `IsAdsAvailable`)
- `[HH:mm:ss] [TEST]` / `[TEST_ERR]` — `HiddenRoles` / `ShowAllPlayerRoles` snapshot & card count
- `[HH:mm:ss] [THROW]` — Ordered 11-step `Step 1-2`, `Step 3-7`, `Step 8-10 (ClientDispatch=SENT | ServerResponse=AWAITING_RESPONSE_THROW_STUFF)`, `Step 11 (UI)`
- `[HH:mm:ss] [CHAT]` — Live chat capture, `channelChatJoined`, visible/total rows, `NO_AUTHORIZED_DATA`

---

## 3. Physical iPhone Acceptance Checklist (For User Execution)

1. Inject `AdsControl.dylib` from Artifact `16263513937` into `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`), sign, and install on test iPhone.
2. **Startup & Lobby:** Open `WOLVESVILLE TOOLKIT` launcher -> `Logs` tab; verify `[ATTACH]` and no crash.
3. **Enter Match (`RolePick` -> `Night`/`Day`):** Verify zero crash at `RolePick`, `Show All Player Roles` displays local role (and any authorized fixture/revealed roles) on cards, and restores original UI when toggled OFF.
4. **Multi-Channel Chat:** Verify Active Channel Lock keeps the joined channel ON, secondary toggles filter/restore buffered messages without data loss, and `Reset` does not persist locked state across matches.
5. **Spam Throw Item:** Select an owned item in match, set `Target Seat`, toggle ON, tap `Validate & Throw (1x)`, and check `[THROW]` Steps 1–11 in `Logs` + live `ResponseThrowStuff` animation in game.
6. **Background / Foreground & Match End:** Background the app and return; finish the match and confirm timers stop, card badges restore, and match state resets to Lobby.
