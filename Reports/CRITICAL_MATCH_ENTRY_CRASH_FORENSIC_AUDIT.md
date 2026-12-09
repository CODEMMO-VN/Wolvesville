# CRITICAL MATCH-ENTRY CRASH — FORENSIC AUDIT & FIX REPORT

**Target Binary:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, v`5.40.1196`, ARM64 `UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, IL2CPP Metadata v31)  
**Skills Read & Applied:**
- `thorough-coder` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\thorough-coder\SKILL.md`) — Read-before-edit, full call-path tracing from `AdsControlEntry` → `AdsControlLifecycle` → timers → `Il2CppRuntimeBridge` → `UnityFramework`.
- `verify-changes` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\verify-changes\SKILL.md`) — Execution-based verification via unit/regression tests and ARM64 CI artifact validation.

---

## A. Baseline
- **Pre-Fix Commit:** `97080a634bffce51f2dd9356bb9a933aa27268a1` (`main`)
- **Post-Fix Commit:** `02fd1cda9eecd997efcd981dbd4cbda602ec1e4c` (`main`)
- **Screenshot Context:** `RolePick` (`TimeSystem.Stage = 2`) right after entering a match, with `AdsFloatingLauncher` already attached and visible.

---

## B. Crash Evidence & Log Availability
- **iOS `.ips` Crash Report / Device Console Log:** Not present in workspace (`Logs/` contains only `windows_preflight.log` and `windows_preflight_matrix.log`).
- **Crash Type / Exception / Termination Reason / Fault Address / Crashing Thread / Backtrace:** `UNKNOWN` (`BLOCKED` — cannot be claimed without an actual `.ips` crash report from the iPhone).
- **DYLD Loading:** Ruled out (`AdsFloatingLauncher` is visibly rendered on the `RolePick` screen in the reference screenshot).
- **How to Collect the Exact `.ips` Log on iPhone (if crash recurs on `02fd1cd`):**
  1. On iPhone: `Settings → Privacy & Security → Analytics & Improvements → Analytics Data`, locate `LngSi-YYYY-MM-DD-HHMMSS.ips` (or `JetsamEvent-*`).
  2. Or via Mac/Windows: Xcode → `Window → Devices and Simulators → View Device Logs` (or `idevicecrashreport -e ./Logs`).

---

## C. Confirmed Match-Entry Crash Risk Vectors & Fixes (`02fd1cd`)

Independent inspection of `Source/Il2CppRuntimeBridge.m` against `UnityFramework` (`dump.cs` + ARM64 disassembly) identified 3 concrete crash/exception vectors during `RolePick` (`Stage = 2`) match entry:

| ID | File & Method | Condition / Root Cause | Binary Evidence | Fix Applied (`02fd1cd`) | Status |
|---|---|---|---|---|---|
| **C-01** | `Il2CppRuntimeBridge.m` (`captureLiveChatSnapshotWithAllowedChannelMask:`) | `MultiChannelChatManager` 1.0s `syncTimer` (started at launch in `AdsControlLifecycle.m`) treated `Stage = 2` (`RolePick`) as `inMatch = YES` and could invoke `List.Clear()`, `List.Add()`, and `InGameChatLogController.Reload()` (`0x55EC0E0`) while `_enhancedScroller`, `_rectChatCanvas`, or `_txtCheckTextSize` were inactive/uninitialized. | `InitData()` (`0x55ECAD8`) branches directly to `0x55ecb70: bl #0x788c70` (`NullReferenceException`) if `_rectChatCanvas` (`0x128`) or `_txtCheckTextSize` (`0x148`) is null; `Reload()` calls `EnhancedScroller.ReloadData`. | Restricted `Clear/Add/Reload` to `stage >= 3 && stage <= 7` (`chatStageReadyForFilter`), verified `_enhancedScroller`, `_rectChatCanvas`, and `_txtCheckTextSize` are non-null and alive (`chatUiReadyForReload`), and validated non-generic method signatures (`0`, `1`, `0` params). | `VERIFIED_SOURCE` / `FIXED` |
| **C-02** | `Il2CppRuntimeBridge.m` (`applyPlayerCardRoleIndicatorsWithAuthorizedRoles:`) | If `ShowAllPlayerRoles` was persisted `ON`, its 2.0s timer invoked `PlayerController.ShowRevealRoleUI()` (`0x53CCC68`) during `RolePick` (`Stage = 2`) before `_imgRoleRevealed` (`0xD0`) / `_assetsManager` (`0x458`) finished initialization. | `ShowRevealRoleUI` (`0x53ccce8..0x53ccd40`) invokes `AssetsManager.GetIcon` and `Image.set_sprite` using `[x19, #0x458]` and `[x19, #0xD0]`. | Deferred card UI mutation for `cardStage < 3 \|\| cardStage == 8 \|\| cardStage == 10` and required non-null/alive `_imgRoleRevealed` and non-null `_assetsManager`. | `VERIFIED_SOURCE` / `FIXED` |
| **C-03** | `Il2CppRuntimeBridge.m` (`runOnMainThreadSync:` / `ensureResolved`) | `il2cpp_thread_current` / `il2cpp_thread_attach` were not resolved or checked before calling `il2cpp_runtime_invoke` / `il2cpp_gchandle_*`. | `_il2cpp_thread_current` (`0x786a7c`, `ext=True`) and `_il2cpp_thread_attach` (`0x786a80`, `ext=True`) are exported in `UnityFramework`. | Resolved both symbols and added `ensureIl2CppThreadAttached` inside `runOnMainThreadSync:`. | `VERIFIED_SOURCE` / `FIXED` |

---

## D. Module Conflict & Resource Matrix

| Resource | Ads Control | Multi-Channel Chat | Show All Roles | Spam Throw Item | Shared UI / Lifecycle | Conflict Assessment |
|---|---|---|---|---|---|---|
| **IL2CPP Runtime** | On-demand (`Refresh` / toggle) | 1.0s `dispatch_source` timer | 2.0s `NSTimer` (only when ON) | On-demand (`Validate & Throw`) | None | Serialized via `runOnMainThreadSync:` on main queue; `ensureIl2CppThreadAttached` now guards all calls |
| **Timer** | None | `syncTimer` (paused in background) | `liveSyncTimer` (stopped on OFF/dealloc) | None | 3 one-shot `dispatch_after` at launch | Independent timer objects; no duplicate timer registration (`if (self.syncTimer) return;`) |
| **Observer** | None | None | None | None | 4 `NSNotificationCenter` observers (removed in `dealloc`) | Single registration in `startIfTargetApplication` (`if (self.started) return;`) |
| **GCHandle** | None | `trackedChatRowHandles` (cleared on match end/list change) | None | None | None | Isolated to `InGameChatLogController._lsMessageViewData` rows; cleared on teardown |
| **Main Thread** | `nw_path_monitor` on main queue | `dispatch_get_main_queue()` | Main-thread `NSTimer` | `runOnMainThreadSync:` | Main-thread UIKit | No background-thread UIKit or IL2CPP mutations |
| **A/B Isolation** | `BLOCKED` (no device) | `BLOCKED` (no device) | `BLOCKED` (no device) | `BLOCKED` (no device) | `BLOCKED` (no device) | Requires physical iPhone test run |

---

## E. Verification & Regression Results

- **Static Audit (`python Tests/static_audit.py`):** `VERIFIED_STATIC` — `STATIC_AUDIT files=64 checks=285 errors=0`.
- **Unit & Regression Tests (`python Tests/test_adscontrol_logic.py`):** `VERIFIED_TEST` — `Ran 51 tests in 0.032s — OK` (includes `TestMatchEntryCrashGuards` verifying `RolePick` `Stage = 2` deferral, UI readiness checks, and `il2cpp_thread_attach`).

---

## F. Build & Artifact

- **ARM64 CI Build:** `VERIFIED_STATIC` (Theos `ARCHS := arm64`, `TARGET := iphone:clang:latest:14.0`, single-pass compilation of all `.m`/`.mm` files in `Makefile`)
- **Commit:** `02fd1cda9eecd997efcd981dbd4cbda602ec1e4c`
- **GitHub Actions Run ID:** `48257605876` (`completed` / `success`)
- **Artifact ID:** `16261647415` (`AdsControl-iOS-ARM64-Theos`, `316,269` bytes)

---

## G. Device Verification

- **Physical Device Verification:** `BLOCKED` (0 launches / 0 match entries executed on a physical iPhone in this environment).
- **Next Step:** Install `AdsControl-iOS-ARM64-Theos` (Run `48257605876`, Artifact `16261647415`) on the test iPhone, enter a match past `RolePick` (`Stage = 2`), and if any crash still occurs, export the `.ips` crash report for exact backtrace symbolication.
