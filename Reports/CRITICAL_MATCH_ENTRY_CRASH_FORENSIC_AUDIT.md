# CRITICAL MATCH-ENTRY CRASH — FORENSIC AUDIT & FIX REPORT

**Target Binary:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, v`5.40.1196`, ARM64 `UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, IL2CPP Metadata v31)  
**Skills Read & Applied:**
- `thorough-coder` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\thorough-coder\SKILL.md`)
- `verify-changes` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\verify-changes\SKILL.md`)

---

## A. Baseline & Final Fix Commits
- **Pre-Fix Commit:** `97080a634bffce51f2dd9356bb9a933aa27268a1` (`main`)
- **Stage/Thread Hardening Commit:** `02fd1cda9eecd997efcd981dbd4cbda602ec1e4c` (`main`, Run `48257605876`, Artifact `16261647415`)
- **Exact `.ips` Root Cause Fix Commit:** `8cad5e6fc4df05f094afc4d823a8865a753b2456` (`main`)

---

## B. Crash Evidence (`C:\Users\ADMIN\Downloads\LngSi-2026-12-09-145603.ips`)
- **Incident ID:** `52CCFD3A-21D4-44E6-99B9-39BAD4B236B3` (`iPhone OS 16.7.16 (20H392)`)
- **Crash Type:** `EXC_BAD_ACCESS` (`SIGSEGV`)
- **Subtype / Fault Address:** `KERN_INVALID_ADDRESS at 0x000000005bbe0020`
- **Crashing Thread:** `Thread 0` (`com.apple.main-thread`)
- **Loaded Images:**
  - `AdsControl.dylib`: `0x105ec8000` (UUID `d47fc54a-0427-3b65-acec-27307d0bc0c6`)
  - `UnityFramework`: `0x111afc000` (UUID `c7d3aed6-ec35-31ec-b0a9-d8678a884e79`)
- **Exact Backtrace:**
  - `#00 UnityFramework + 0x78a978` (`il2cpp_gchandle_get_target` @ `0x78a95c`)
  - `#01 AdsControl.dylib + 0xead8`
  - `#02 AdsControl.dylib + 0x979c`
  - `#03 AdsControl.dylib + 0xe1a8`
  - `#04 AdsControl.dylib + 0x1d8ec` (`MultiChannelChatManager.syncNow`)
  - `#05 AdsControl.dylib + 0x1d544` (`dispatch_source` 1.0s timer)
  - `#06–#10 libdispatch.dylib` (`_dispatch_source_invoke` → `_dispatch_main_queue_drain`)
- **Registers at Crash:** `x0 = 1539184456 (0x000000005bbe1748)`, `esr = 1442840704 (Address size fault)`

---

## C. Confirmed Root Cause & Fixes

### 1. Primary Confirmed Crash Root Cause (`ROOT_CAUSE_CONFIRMED` / `FIXED` in `8cad5e6`)
- **File & Method:** `Source/Il2CppRuntimeBridge.m` (`fn_il2cpp_gchandle_*`, `clearTrackedChatHandles`, `captureLiveChatSnapshotWithAllowedChannelMask:applyFilter:`).
- **Binary Proof (`UnityFramework`):**
  - `il2cpp_gchandle_get_target` (`0x78a95c`):
    `0x78a974: and x22, x0, #0xffffffffffffe000`
    `0x78a978: ldrb w8, [x22, #0x20]  <-- CRASH`
  - `il2cpp_gchandle_free` (`0x78ab1c`) uses the same 64-bit pointer arithmetic (`and x20, x0, #0xffffffffffffe000`).
- **Cause:** In Unity IL2CPP v31 (BoehmGC / Unity GC), `Il2CppGCHandle` is a **64-bit pointer-sized value (`uintptr_t` / `void*`)**, NOT a 32-bit `uint32_t`. `Il2CppRuntimeBridge.m` truncated the returned handle via `uint32_t` and `[NSNumber unsignedIntValue]`, stripping the upper 32 bits (`x0 = 0x000000005bbe1748`) and causing `il2cpp_gchandle_get_target` to dereference `0x000000005bbe0020` (`EXC_BAD_ACCESS`).
- **Fix:** Updated `fn_il2cpp_gchandle_new`, `fn_il2cpp_gchandle_get_target`, and `fn_il2cpp_gchandle_free` to use 64-bit `uintptr_t` and `@((unsigned long long)gc)` / `(uintptr_t)[handleNum unsignedLongLongValue]`.

### 2. Additional Match-Entry Hardening (`VERIFIED_SOURCE` / `FIXED` in `02fd1cd`)
- **C-01:** Deferred `InGameChatLogController.Reload()` / `Clear()` / `Add()` until `stage >= 3 && stage <= 7` and `_enhancedScroller`, `_rectChatCanvas`, `_txtCheckTextSize` are all non-null and alive.
- **C-02:** Deferred `PlayerController.ShowRevealRoleUI()` until `cardStage >= 3 && cardStage != 8 && cardStage != 10` with non-null `_imgRoleRevealed` and `_assetsManager`.
- **C-03:** Resolved `il2cpp_thread_current` (`0x786a7c`) and `il2cpp_thread_attach` (`0x786a80`) and guarded `runOnMainThreadSync:` with `ensureIl2CppThreadAttached`.

---

## D. Module Conflict & Resource Matrix

| Resource | Ads Control | Multi-Channel Chat | Show All Roles | Spam Throw Item | Shared UI / Lifecycle |
|---|---|---|---|---|---|
| **IL2CPP Runtime** | On-demand | 1.0s `dispatch_source` | 2.0s `NSTimer` (if ON) | On-demand | None |
| **GCHandle** | None | `uintptr_t` 64-bit (`trackedChatRowHandles`) | None | None | None |
| **Main Thread** | Main queue | Main queue | Main thread | Main queue | Main thread |

---

## E. Verification & Regression Results

- **Static Audit (`python Tests/static_audit.py`):** `VERIFIED_STATIC` — `STATIC_AUDIT files=64 checks=285 errors=0`.
- **Unit & Forensic Tests (`python Tests/test_adscontrol_logic.py`):** `VERIFIED_TEST` — `Ran 51 tests in 0.024s — OK` (explicitly asserts 64-bit `uintptr_t` / `unsignedLongLongValue` and bans `uint32_t` / `unsignedIntValue` for `il2cpp_gchandle_*`).

---

## F. Build & Artifact

- **Commit:** `8cad5e6fc4df05f094afc4d823a8865a753b2456`
- **GitHub Actions Run ID:** `48258166883` (`completed` / `success`)
- **Artifact ID:** `16262260359` (`AdsControl-iOS-ARM64-Theos`, `316,402` bytes)

---

## G. Device Verification

- **Pre-fix Crash Reproduced:** `LngSi-2026-12-09-145603.ips` (`EXC_BAD_ACCESS` at `UnityFramework + 0x78a978`).
- **Post-fix (`8cad5e6`) Physical Device Verification:** `BLOCKED` (pending installation and match-entry re-test of Artifact `16262260359` on the iPhone).
