# SOLSTICE-H — WOLVESVILLE TOOLKIT: FULL PROJECT AUDIT REPORT

- **Target App:** Wolvesville `5.40.1196` (`com.Heallios.WerewolvesVoiceOnline`, `UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`)
- **Branch:** `main`
- **Code Commit (ARM64 CI Verified):** `01de7a89abb0653de4fd98bba1ae1944c80f4aae` (`01de7a8`)
- **CI Build:** GitHub Actions Run `#103` (`48481139494`) — `Success` (`1m 13s`), Artifact `AdsControl-iOS-ARM64-Theos` (`313 KB`, `sha256:5932dfbd0cfab8b9aa5696affc434429ac4331480ad18211f05db68aadf4171c`)
- **Skills Applied:** `code-review-checklist`, `systematic-debugging`, `testing-patterns`, `thorough-coder`, `verify-changes`, `clean-code`

---

## A. Project Overview

- **Branch / HEAD:** `main` at `01de7a8` (code) + this report commit.
- **Total Source Files:** `52` files in `Source/` (`25` `.h/.m/.mm` pairs + `AdsLogoData.h` + `AdsControlEntry.mm`), with all `26` implementation files compiled in `Makefile` (`AdsControl_FILES`, `-fobjc-arc -fvisibility=hidden -O2 -Wall -Wno-unused-parameter`, `ARCHS := arm64`).
- **Active Modules:** `8` functional/infrastructure modules (`ToolkitCore/UI`, `Login Persistence`, `AdsControl / Ads Bypass`, `Remove 1st-Night Curtain (F-001)`, `Spam Throw Item`, `F-002 OUT TO HOME`, `AnonymousIdentityDisplay`, `Toolkit Debug & Diagnostics`).
- **Overall Architecture:** Constructor dylib (`AdsControlDylibInit` in `Source/AdsControlEntry.mm`) -> `AdsControlLifecycle` (singleton managing floating launcher, 5-tab `AdsControlPanel` [`Dash`, `Set`, `Ads`, `Logs`, `TEST`], app lifecycle observers) -> modular Managers/Controllers -> shared `Il2CppRuntimeBridge` (`dlsym`/`dlopen` on `UnityFramework`, `il2cpp_runtime_invoke`, `il2cpp_field_*`, ObjC method swizzling).
- **Main Dependencies:** `UIKit`, `Foundation`, `QuartzCore`, `CoreGraphics`, `Network` (`NWPathMonitor`), `UnityFramework` IL2CPP C API.

---

## B. Module Inventory

| Module | UI | Logic | Hook | Runtime Integration | Tests | Status |
|---|---|---|---|---|---|---|
| **Toolkit Core / Floating UI** | Dash/Set/Ads/Logs/TEST (`AdsControlPanel`, `AdsFloatingLauncher`) | `AdsControlLifecycle`, `AdsFloatingDragHandler`, `AdsFloatingPositionStore`, `AdsOverlayTheme` | Constructor + `NSNotificationCenter` | `UIWindow` overlay + safe-area clamping | `TestAdsControlLogic`, `static_audit` | **PARTIALLY VERIFIED** (Static/Unit/Build PASS; Device UI `UNVERIFIED`) |
| **Login Persistence** | None (automatic lifecycle) | `flushLoginPreferencesIfNeeded` | Background & Terminate observers | `NSUserDefaults` + `UnityEngine.PlayerPrefs.Save` | `test_1_login_persistence_flush_wiring` | **PARTIALLY VERIFIED** (Static/Unit/Build PASS; Device relaunch `UNVERIFIED`) |
| **AdsControl / Ads Bypass** | `Ads` tab (`adsControlSwitch`, `refreshButton`, labels) | `AdsEntitlementService` (`atomic_bool`, `AdsDiagnosticEventState`) | ObjC swizzles (`GADInterstitialAd`, `GAMInterstitialAd`, `GADAppOpenAd`, `GADU*`, `GADBannerView`, `GAMBannerView`, `GADNativeTemplateView`) | `EndMatchAdSetting`, `ClientSetting.isAllowShowBannerAds`, `HideBannerAds`, `InterstitialAdsHideCallback` | `test_2_ads_bypass_success_flow_and_sdk_swizzle`, `test_expanded_admob_gam_gadu_hooks_and_banner_suppression` | **PARTIALLY VERIFIED** (Static/Unit/Build PASS; Live WePlay/AdMob `UNVERIFIED`) |
| **Remove 1st-Night Curtain (F-001)** | `TEST` tab (`MiscSectionView` switch) | `MiscManager` (`0.5s` timer) | None (runtime polling/mutation) | `InGameDataAdmin.lsPlayerController` (`PlayerController[]`), `stage 2..7`, `_goCurtainFirstNight` | `test_3_remove_first_night_curtain_array_fix_and_stages`, `TestF001CurtainRemoval` | **PARTIALLY VERIFIED** (Static/Unit/Build PASS; Live match `UNVERIFIED`) |
| **Spam Throw Item** | `TEST` tab (`MiscSectionView` slider, item picker, switch, 1x button) | `MiscThrowItemController`, `MiscSettings` | None (`il2cpp_runtime_invoke`) | `ThrowItemsModel.listThrowItems`, `InGameDataAdmin.itemThrow`, `SendThrowItem(4)` | `TestSpamThrowItemFullRepair`, `TestPrompt04ThrowItemAudit` | **PARTIALLY VERIFIED** (Static/Unit/Build PASS; Server `ResponseThrowStuff` `UNVERIFIED`) |
| **F-002 OUT TO HOME** | `TEST` tab (`F002OutToHomeSectionView` button + status) | `F002OutToHomeManager` (6-state machine, `requestGeneration`, `8s` timeout) | None (`il2cpp_runtime_invoke`) | `OnEventPlayerWantToQuit(false)` + `WaitGameConnectionCleanUpAndBackToHome()` + `BackToMenuScene` fallback | `TestF002OutToHome`, `test_f002_state_machine_and_home_transition_wiring`, `test_f002_state_machine_scenarios` | **PARTIALLY VERIFIED** (Static/Unit/Build PASS; Live match & staging backend `UNVERIFIED`) |
| **AnonymousIdentityDisplay** | `TEST` tab (`AnonymousIdentitySectionView` switch + status) | `AnonymousIdentityManager` (`1.5s` watcher) | None (GCHandle + `Reload()`) | `InGameChatLogController._lsMessageViewData`, `lsPlayerController` (`PlayerController[]`), `isHideSeat` | `TestAnonymousIdentityDisplay`, `test_anonymous_identity_uses_array_roster_and_field_set_guard` | **PARTIALLY VERIFIED** (Static/Unit/Build PASS; Live Jail/InBed/Hell `UNVERIFIED`) |
| **Toolkit Debug & Diagnostics** | `Logs` tab (`logsTextView`, Copy/Clear) | `ToolkitDebugManager`, `ToolkitDebugLogger`, `ToolkitDebugExporter`, `AdsDiagnosticLogger` | None | Ring buffer + crash snapshot + disk flush | `TestToolkitDebugSystem` | **PARTIALLY VERIFIED** (Static/Unit/Build PASS; Device logs `UNVERIFIED`) |
| **Show All Player Roles** | Removed (`acb93cb`) | Removed | Removed | Removed | Removal verified | **REMOVED** |
| **Multi-Channel Chat** | Removed (`621bfa3`) | Removed | Removed | Removed | `test_multi_channel_chat_removed_and_native_chat_preserved` | **REMOVED** |
| **Auto Vote / Auto Cast / Auto Pass Bomb / Reaction Macro** | None | None | None | None | N/A | **NOT IMPLEMENTED** (research/discovery concepts only, 0 source files) |

---

## C. Findings

1. **AUDIT-001 (HIGH) — `AnonymousIdentityDisplay`: `lsPlayerController` treated as `List<>` instead of `PlayerController[]`**
   - **Module / File / Method:** `AnonymousIdentityDisplay` / `Source/Il2CppRuntimeBridge.m` / `inspectAndApplyAnonymousIdentityDisplayWithEnabled:diagnosticDetail:`
   - **Root Cause:** `InGameDataAdmin.lsPlayerController` (`0x58`) is a C# array (`PlayerController[]`), not `List<PlayerController>`. Reading `_items` and `_size` always returned `NULL` / `0`, leaving `playerIdToSeat` empty (`@{}`).
   - **Evidence:** `dump.cs` (`PlayerController[] lsPlayerController`) and `Source/Il2CppRuntimeBridge.m:1522-1542` prior to `01de7a8`.
   - **Impact:** Any anonymous message missing `seatIdx` but carrying `playerId` could not map back to a seat and always fell into `AnonymousIdentityStatusUnmapped`.
   - **Fix:** Iterated `rosterObj` directly as `Il2CppArray *` via `p_array_length` and `p_array_object_header_size()` in commit `01de7a8`.
   - **Regression Test:** `test_anonymous_identity_uses_array_roster_and_field_set_guard` (`PASS`).

2. **AUDIT-002 (MEDIUM) — `AnonymousIdentityDisplay`: Unguarded `p_field_set_value` calls**
   - **Module / File / Method:** `AnonymousIdentityDisplay` / `Source/Il2CppRuntimeBridge.m` / `inspectAndApplyAnonymousIdentityDisplayWithEnabled:` & `restoreAnonymousIdentityMaskIfNeeded`
   - **Root Cause:** `ensureResolved` only requires `p_field_get_value` in `hasSymbols`, while `p_field_set_value` was invoked without a NULL check at lines 1631 and 1691.
   - **Impact:** Potential NULL function-pointer dereference if `il2cpp_field_set_value` failed to resolve.
   - **Fix:** Added `&& strongSelf.p_field_set_value` guards in commit `01de7a8`.
   - **Regression Test:** `test_anonymous_identity_uses_array_roster_and_field_set_guard` (`PASS`).

3. **AUDIT-003 (HIGH, fixed in `c38efb8`) — `AdsControl`: Narrow AdMob swizzle & unblocked `ClientSetting.isAllowShowBannerAds`**
   - **Root Cause:** Only `GADInterstitialAd` was swizzled; `GAMInterstitialAd`, `GADAppOpenAd`, `GADU*` Unity wrappers, `GAMBannerView`, `GADNativeTemplateView`, and `ClientSetting.isAllowShowBannerAds` (`0xB8`) were uncovered. WePlay ad was confirmed via binary string search (`0` `"WePlay"` hits) to be an external AdMob/Mediation creative.
   - **Fix:** Expanded swizzle tables (`gPresentHooks`, `gShowFullScreenHooks`, `gBannerWindowHooks`, `gBannerShowHooks`), added `hideAdBannerViewsRecursively`, and suppressed/restored `ClientSetting.isAllowShowBannerAds`.
   - **Regression Test:** `test_expanded_admob_gam_gadu_hooks_and_banner_suppression` (`PASS`).

4. **AUDIT-004 (CRITICAL, fixed in `c38efb8`) — `F-002 OUT TO HOME`: Hang at `Success (Client Dispatched)`**
   - **Root Cause:** `InGameEventManager.OnEventPlayerWantToQuit(false)` (`0x55FD104`) only disconnects multiplayer + Vivox and never invokes `RealTimeManagerPortal.WaitGameConnectionCleanUpAndBackToHome()` (`0x5580880`) -> `HloMatchmaking.BackToMenuScene` (`0x520C208`).
   - **Fix:** Implemented 6-state machine (`F002OutToHomeState`), generation-token stale-callback guard, `WaitGameConnectionCleanUpAndBackToHome()` invocation, `4.0s` `BackToMenuScene` fallback, `8.0s` timeout unlock, and background cancellation.
   - **Regression Test:** `test_f002_state_machine_and_home_transition_wiring`, `test_f002_state_machine_scenarios` (`PASS`).

5. **AUDIT-005 (MEDIUM, historical reports) — Stale/Optimistic Old Reports**
   - Older reports (e.g. `FINAL_100_PERCENT_FUNCTIONAL_AUDIT.md`, `FULL_PROJECT_COMPLETION.md`) do not reflect subsequent removals (`Show All Player Roles`, `Multi-Channel Chat`) or the recent defects fixed in `6756d23`, `c38efb8`, and `01de7a8`.

---

## D. Runtime Bridge Audit

- **Binding:** `Il2CppRuntimeBridge` dynamically resolves `il2cpp_*` symbols from `RTLD_DEFAULT` / `UnityFramework` (`ensureResolved`), never caching stale `domainReady` across unready states.
- **RVA / Offset / Array vs List:** All `lsPlayerController` consumers (`applyFirstNightCurtainRemovalWithEnabled:`, `inspectOrExecuteThrowItemWithEnabled:`, and now `inspectAndApplyAnonymousIdentityDisplayWithEnabled:`) consistently treat `lsPlayerController` as `PlayerController[]` (`Il2CppArray *`). `ThrowItemsModel.listThrowItems` and `_lsMessageViewData` are `List<>` (`_items` + `_size`).
- **Thread & Attachment:** `runOnMainThreadSync:` dispatches synchronously to the main queue when called off-main-thread and calls `ensureIl2CppThreadAttached` (`il2cpp_thread_current()` / `il2cpp_thread_attach(domain)`).
- **GCHandle & Object Lifetime:** `trackedAnonMsgHandles` stores `il2cpp_gchandle_new(msgObj, false)` handles, frees them on `dealloc`, stage guard exit, match end, or controller pointer change (`clearTrackedAnonHandlesLocked`), and verifies `isUnityObjectAlive:` (`m_CachedPtr != NULL`) before invoking Unity methods.
- **Hook Registration:** `installAdMobSuppressionHooksIfNeeded` runs once via `dispatch_once` and stores original `IMP`s cleanly in static tables.

---

## E. Integration Audit

- **Shared Runtime Bridge:** All modules share `[Il2CppRuntimeBridge sharedBridge]`. No module clears another module's state; `restoreAnonymousIdentityMaskIfNeeded` only touches `trackedAnonMsgHandles` and `isHideSeat`.
- **Lifecycle Coordination (`AdsControlLifecycle.m`):**
  - Launch & Foreground: re-arms Ads suppression if `adsControlEnabled`, refreshes curtain removal (`applyFirstNightCurtainRemovalIfNeeded`), restarts AnonymousIdentity watcher.
  - Background: flushes `PlayerPrefs.Save()`, cancels active F-002 flow (`cancelActiveFlowForReason:`), stops `SpamThrow` & curtain watcher (`stopActiveTestsForReason:`), pauses AnonymousIdentity watcher, flushes debug logs.
  - Terminate: flushes `PlayerPrefs.Save()` and debug logs.
- **No Cross-Module Hook Conflicts:** ObjC swizzles only gate AdMob/GAM/GADU classes and do not affect `LoginUiController`, `PlayerController`, `RealTimeManagerPortal`, or `InGameChatLogController`.

---

## F. Performance Audit

- **Timers:** `MiscManager` curtain watcher (`0.5s`, main queue `dispatch_source_t`), `AnonymousIdentityManager` (`1.5s`, main queue `dispatch_source_t`), `MiscThrowItemController` (`0.5s–5.0s` clamped `NSTimer`, invalidated on `dealloc` / match end / background), `F002OutToHomeManager` (`0.5s`, max `16` ticks = `8.0s`, invalidated on completion/timeout/background/`dealloc`).
- **Memory & Ring Buffers:** `AdsDiagnosticLogger` and `ToolkitDebugLogger` cap event buffers to avoid unbounded growth; `GCHandle`s are freed on `dealloc` and scene/stage transitions.
- **Main Thread:** UI rendering dispatches asynchronously to main queue; IL2CPP calls run via `runOnMainThreadSync:` only when triggered by user action or bounded timer ticks.

---

## G. Testing Results

- **Static Audit:** `python Tests/static_audit.py` -> `STATIC_AUDIT files=52 checks=243 errors=0` (**PASS**).
- **Unit & Regression Tests:** `python Tests/test_adscontrol_logic.py` -> `Ran 59 tests in 0.053s` (**OK**).
- **ARM64 Build (CI):** GitHub Actions Run `#103` (`48481139494`, commit `01de7a8`) -> `Success` (`1m 13s`), artifact `AdsControl-iOS-ARM64-Theos` (`313 KB`, `sha256:5932dfbd0cfab8b9aa5696affc434429ac4331480ad18211f05db68aadf4171c`) (**PASS**).
- **Device Runtime Tests:** **UNVERIFIED** (no physical iPhone attached/tested in this session).

---

## H. Changes Made (Latest Audit Cycle)

- `Source/Il2CppRuntimeBridge.m` (commit `01de7a8`): Fixed `lsPlayerController` `PlayerController[]` iteration in `inspectAndApplyAnonymousIdentityDisplayWithEnabled:` and guarded `p_field_set_value` calls.
- `Tests/test_adscontrol_logic.py` (commit `01de7a8`): Added `test_anonymous_identity_uses_array_roster_and_field_set_guard`.
- `Reports/FULL_PROJECT_AUDIT_REPORT.md`: Added this full project audit report.

---

## I. Remaining Issues & Unverified Items

- **Physical Device Verification (`UNVERIFIED`):** End-to-end execution on a real iPhone (`Wolvesville 5.40.1196`) is required to confirm:
  1. Remember Login persistence across app kill/relaunch.
  2. Live suppression of AdMob/WePlay Interstitial & Banner ads without loading-overlay lockups.
  3. Live 1st-Night Curtain removal (`RolePick` + `Night`).
  4. Live `OUT TO HOME` transition back to `HomeController` and staging backend `Flee / Rank / Reputation` classification.
  5. Live `Spam Throw Item` (`ResponseThrowStuff`) and `AnonymousIdentityDisplay` (`InJail`, `InBed`, `Hell`) against real server payloads.

---

## J. Final Status

- **Static / Source / Unit / Regression / ARM64 CI Build:** **VERIFIED** (`0` static errors across `52` files/`243` checks; `59/59` unit tests PASS; ARM64 CI Run `#103` `Success`, `313 KB`).
- **Overall Project (Including Live Device Runtime & Staging Backend):** **PARTIALLY VERIFIED** — live device runtime and staging backend behaviors remain **UNVERIFIED** until tested on a physical iPhone.
