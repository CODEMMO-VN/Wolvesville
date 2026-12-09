# Runtime Bridge & Lifecycle Safety Audit (`Source/`)

- **Baseline Commit:** `8377ea8eae21089791b25de916ce5e2cad9e047c`
- **New Concurrency & Lifecycle Defects Discovered & Fixed (`VERIFIED_SOURCE` / `VERIFIED_TEST`):**
  1. **Orphaned Async Timer Race (`ShowAllPlayerRolesController.m`):** Calling `stopLiveSync` before a background-queued `dispatch_async(main_queue, schedule)` block executed could allow `liveSyncTimer` to start after `ShowAllPlayerRoles` was turned OFF. Added `atomic` `liveSyncRequested` flag checked inside `schedule`.
  2. **Re-entrant Double Refresh (`HiddenRolesManager.m`):** `setShowAllPlayerRoles:` + `HiddenRolesSectionView.handleShowRolesChanged:` + `2.0s` timer could launch overlapping `refreshTestDataWithCompletion:` calls. Added `atomic` `isRefreshing` re-entrancy guard.
  3. **Stale `nw_path_monitor` Completion Race (`AdsEntitlementService.m`):** Disabling `Ads Control` while `verifyWithCompletion:` was in-flight could let `finish` overwrite the OFF state. Added monotonic `checkGeneration` + `adsControlEnabled` check inside `finish`.
- **Previously Fixed Safety Guards Confirmed Intact (`VERIFIED_SOURCE`):**
  - `Il2CppRuntimeBridge.m`: `ensureResolved` non-latching early-init guard, `10` `Il2CppBridgeState`s, `isUnityObjectAlive:` (`m_CachedPtr != NULL`), `isQuitting` (`0x159`), `get_isDead()` (`0x53C5534`), and `SendThrowItem(4)` signature validation.
  - `AdsControlLifecycle.m`: `removeObserver:self` + `clearAllCardIndicators` + `stopActiveTestsForReason:` in `dealloc`.
