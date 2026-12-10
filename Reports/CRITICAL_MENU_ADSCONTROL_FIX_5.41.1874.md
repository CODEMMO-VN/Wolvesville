# WOLVESVILLE TOOLKIT — CRITICAL MENU & ADSCONTROL BLACK SCREEN FIX (5.41.1874)

- **Target App:** Wolvesville `5.41.1874` (`54101874`, `com.Heallios.WerewolvesVoiceOnline`)
- **Branch:** `main`
- **Code Commit:** `75b1b9b0a5018649f2fa89abdb586f2bc269878a` (`75b1b9b`)
- **CI Build:** GitHub Actions Run `#107` (`48501457403`) — `Success` (`54s`), Artifact `AdsControl-iOS-ARM64-Theos` (`319 KB`, `sha256:8afb7b2ece05ad3959759d517b0f99c24c0f2765438bbf5526396d9bc32e0dff`)

---

## 1. BUG-001 — MENU CANNOT REOPEN

- **Root Cause:**
  1. `AdsControlLifecycle` previously attached `self.overlayRoot` directly to `[self findActiveKeyWindow]` and listened to `UIWindowDidBecomeKeyNotification`. When enabling a module or triggering an overlay/popup/AdMob window, `UIWindowDidBecomeKeyNotification` caused `ensureOverlayAttached` to re-parent `self.overlayRoot` into a transient `UIWindow` (which disappeared on dismissal) or leave `self.overlayRoot` buried behind Unity/game subviews, while `togglePanel` did not re-ensure attachment or z-order.
  2. `AdsFloatingDragHandler` latched `self.isDragging = YES` on `UIPanGestureRecognizerStateBegan` and only cleared it on `Ended`/`Cancelled` (not `Failed` or tap fallback), blocking subsequent taps if a pan gesture failed/interrupted.
  3. `AdsControlLifecycle.closePanel` cleared `self.activePanel = nil` while `dismissAnimatedWithCompletion:` still animated `panel` in `overlayRoot` for `0.14s`, without explicit `isMenuOpen` / `cancelPendingDismiss` synchronization.
- **Files & Methods Changed:**
  - `Source/AdsControlLifecycle.m`: Added dedicated passthrough `AdsControlOverlayWindow : UIWindow` (`windowLevel = UIWindowLevelStatusBar + 100.0`, `hitTest:` passthrough, never calling `makeKeyAndVisible`), `isMenuOpen`, `hasOpenedMenuOnce`, `ensureOverlayAttached` z-order enforcement, and menu logs (`OPEN_REQUESTED`, `OPENED`, `CLOSE_REQUESTED`, `CLOSED`, `REOPEN_REQUESTED`, `REOPEN_FAILED`, `WINDOW_STATE_CHANGED`).
  - `Source/AdsControlPanel.h/.m`: Added `-[AdsControlPanel cancelPendingDismiss]`.
  - `Source/AdsFloatingDragHandler.m`: Cleared `isDragging` on `Failed`/other states and on tap fallback; added `GESTURE_STATE_CHANGED` logs.
- **Regression Tests:** `test_bug001_dedicated_overlay_window_and_menu_reopen_sequences` (verifies wiring + all 5 sequences: `Open->Close->Open`, `Open->Enable->Close->Open`, `Open->Enable A->Enable B->Close->Open`, `Open->Disable->Close->Open`, `Open->BG->FG->Open`) — **PASS**.

---

## 2. BUG-002 — ADSCONTROL BLACK SCREEN

- **Root Cause:**
  1. `adscontrol_gaduFullScreenShow` in `Source/Il2CppRuntimeBridge.m` passed `nil` to `dispatchSuppressedFullScreenCleanup(nil, ...)`, so `adDidDismissFullScreenContent:` never fired on `GADUInterstitial` / `GADUAppOpenAd` (leaving AdMob/Unity `AdShowSession` / `UtilityUI.ShowLoadingWaiting(true, "")` hanging with a black/dark overlay).
  2. `invokeInterstitialHideCallbackIfSafe` only called `AdsManager.InterstitialAdsHideCallback` without clearing `UtilityUI.ShowLoadingWaiting(false, "")` (`2` args in `5.41.1874`) or dismissing any stray presented `GAD*`/`GAM*` view controller.
  3. Lack of per-ad duplicate-dismiss guard could fire dismiss callbacks multiple times.
- **Source Changes:**
  - `Source/Il2CppRuntimeBridge.m`: Updated `adscontrol_gaduFullScreenShow` to pass `self`, added `kAdControlSuppressedAssocKey` duplicate guard (`CALLBACK_DUPLICATED`), invoked `adDidDismissFullScreenContent:` on `delegate` or `adObj`, dismissed stray `GAD*`/`GAM*` presented VCs (`OVERLAY_REMOVED`), and called `UtilityUI.ShowLoadingWaiting(false, "")` (`2` args) inside `invokeInterstitialHideCallbackIfSafe`.
  - `Source/AdsEntitlementService.h/.m`: Added `AdsLifecycleState` (`IDLE`, `REQUESTING`, `LOADED`, `PRESENTING`, `DISPLAYED`, `DISMISSED`, `FAILED`, `NOT_AVAILABLE`) and `labelForLifecycleState:`.
- **Regression Tests:** `test_bug002_adscontrol_black_screen_cleanup_and_state_machine` — **PASS**.

---

## 3. Shared Lifecycle

- Moving the toolkit UI into a dedicated `AdsControlOverlayWindow` (`UIWindowLevelStatusBar + 100.0`) isolates the menu/launcher from both Unity subview z-order changes and transient AdMob/alert windows.
- `AdsControlOverlayWindow` passes through all touches outside `launcher`/`activePanel` and never calls `makeKeyAndVisible`.

---

## 4. Verification

| Category | Status | Evidence |
|---|---|---|
| **STATIC VERIFIED** | PASS | `python Tests/static_audit.py` -> `STATIC_AUDIT files=52 checks=245 errors=0` |
| **UNIT TESTED** | PASS | `python Tests/test_adscontrol_logic.py` -> `Ran 63 tests in 0.054s — OK` |
| **BUILD VERIFIED** | PASS | GitHub Actions Run `#107` (`48501457403`, commit `75b1b9b`) -> `Success` (`54s`), artifact `AdsControl-iOS-ARM64-Theos` (`319 KB`) |
| **DEVICE VERIFIED** | — | Not run on physical iPhone in this session |
| **DEVICE UNVERIFIED** | REQUIRED | Physical iPhone `5.41.1874` test needed to confirm repeated menu reopen after enabling modules and zero black screen on live ad triggers |
