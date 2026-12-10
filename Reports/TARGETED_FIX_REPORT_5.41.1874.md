# WOLVESVILLE TOOLKIT — TARGETED FIX REPORT (GAME VERSION 5.41.1874)

- **Target App:** Wolvesville `5.41.1874` (`54101874`, `com.Heallios.WerewolvesVoiceOnline`)
- **Branch:** `main`
- **Code Commit:** `941d53739102b44ec1e108f2e1a4dfd24e285e83` (`941d537`, `fix: resolve login termination crash and F002 fallback`)
- **CI Build:** GitHub Actions Run `#105` (`48498698693`) — `Success` (`1m 0s`), Artifact `AdsControl-iOS-ARM64-Theos` (`314 KB`, `sha256:4d75cf5bc4dad1a2191f4430cad8b7fcb304125bada845baa520002e5ad317a8`)

---

## 1. CRASH-001 — Login Persistence Termination Crash

- **Root Cause:** Both `LngSi-2026-12-10-140843.ips` and `LngSi-2026-12-10-140900.ips` showed `UIApplicationWillTerminateNotification` -> `AdsControlLifecycle.handleAppWillTerminate` -> `Il2CppRuntimeBridge.flushLoginPreferencesIfNeeded` -> `UnityFramework + 0x816100` (`il2cpp::vm::Class::Init` dereferencing `NULL + 0xC0`), followed by `Unityplcrash_signal_handler` hanging 5.0s until FrontBoard watchdog `0x8BADF00D`. Calling IL2CPP (`PlayerPrefs.Save()`) during `UIApplicationWillTerminateNotification` occurs after Unity has already begun tearing down the IL2CPP runtime.
- **Source Before:**
  - `AdsControlLifecycle.m`: registered `UIApplicationDidEnterBackgroundNotification` and `UIApplicationWillTerminateNotification`; `handleAppWillTerminate` called `[[Il2CppRuntimeBridge sharedBridge] flushLoginPreferencesIfNeeded]` and `flushToDiskAsync`.
  - `Il2CppRuntimeBridge.m`: had no termination guard in `ensureResolved` or `flushLoginPreferencesIfNeeded`.
- **Source After:**
  - `Source/Il2CppRuntimeBridge.h` & `Source/Il2CppRuntimeBridge.m`: added `atomic_bool gIl2CppAppTerminating`, `+markApplicationTerminating`, and `+isApplicationTerminating`. Both `ensureResolved` and `flushLoginPreferencesIfNeeded` abort any IL2CPP access once `gIl2CppAppTerminating` is set (while `flushLoginPreferencesIfNeeded` still safely synchronizes `NSUserDefaults`).
  - `Source/AdsControlLifecycle.m`:
    - Added `UIApplicationWillResignActiveNotification` -> `handleAppWillResignActive` to flush `PlayerPrefs.Save()` while Unity/IL2CPP is still active.
    - Updated `handleAppDidEnterBackground` to flush synchronously on main thread (if not terminating) and guard queued blocks with `![Il2CppRuntimeBridge isApplicationTerminating]`.
    - Updated `handleAppWillTerminate` to call `[Il2CppRuntimeBridge markApplicationTerminating]`, `[[NSUserDefaults standardUserDefaults] synchronize]`, and `[[ToolkitDebugManager sharedManager].logger flushToDiskAsync]` — **zero IL2CPP or Unity API calls** during termination.
- **Login Persistence Preserved:** Login preferences are flushed on `UIApplicationWillResignActiveNotification` and `UIApplicationDidEnterBackgroundNotification` before Unity teardown begins, plus `NSUserDefaults` sync on termination.
- **Regression Test Result:** `test_crash001_termination_never_invokes_il2cpp_and_preserves_resign_bg_flush` — **PASS**.

---

## 2. F002-001 — OUT TO HOME Fallback (`UtilityUI.ShowLoadingWaiting`)

- **Verified Signature (`5.41.1874` `dump.cs` & `0x5F24760`):**
  - `public static void ShowLoadingWaiting(bool isShow, string owner = "")` (`2` parameters: `bool`, `System.String`).
  - Disassembly at `0x5F24760` confirms `w0` = `isShow` and `x1` = `owner` (`Il2CppString *`).
- **Method Resolution Before vs After:**
  - Before: `p_class_get_method_from_name(uiUtilClass, "ShowLoadingWaiting", 1)` returned `NULL` because the method takes `2` parameters.
  - After (`Source/Il2CppRuntimeBridge.m`, `forceF002BackToMenuSceneFallback`): resolves `p_class_get_method_from_name(uiUtilClass, "ShowLoadingWaiting", 2)`, validates `!p_method_is_generic(hideLoading)` and `p_method_get_param_count(hideLoading) == 2`, constructs `uint8_t show = 0; Il2CppString *ownerStr = strongSelf.p_string_new ? strongSelf.p_string_new("") : NULL; void *args[2] = { &show, ownerStr };`, and invokes `p_runtime_invoke(hideLoading, NULL, args, &exc)`.
- **Regression Test Result:** `test_f002_001_show_loading_waiting_two_args_and_fallback_safety` — **PASS**.

---

## 3. Final Verification

| Category | Classification | Evidence |
|---|---|---|
| Static Audit | **VERIFIED** | `python Tests/static_audit.py` -> `STATIC_AUDIT files=52 checks=243 errors=0` |
| Unit & Regression Tests | **TESTED** | `python Tests/test_adscontrol_logic.py` -> `Ran 61 tests in 0.047s — OK` |
| ARM64 Build | **BUILD VERIFIED** | GitHub Actions Run `#105` (`48498698693`, commit `941d537`) -> `Success` (`1m 0s`), artifact `AdsControl-iOS-ARM64-Theos` (`314 KB`) |
| Git Diff Scope | **VERIFIED** | `4` files changed (`Source/AdsControlLifecycle.m`, `Source/Il2CppRuntimeBridge.h`, `Source/Il2CppRuntimeBridge.m`, `Tests/test_adscontrol_logic.py`) |
| Physical iPhone `5.41.1874` Runtime | **DEVICE UNVERIFIED** / **NOT VERIFIED** | Requires installing the Run `#105` build on a physical iPhone to verify: (1) zero `0x8BADF00D` / `0xC0` crash on app swipe-kill/termination, (2) Remember Login persistence across relaunch, and (3) F-002 fallback hiding loading UI |
