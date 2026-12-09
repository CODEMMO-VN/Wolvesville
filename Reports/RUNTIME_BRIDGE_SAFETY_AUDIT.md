# Runtime Bridge Safety Audit (`Source/Il2CppRuntimeBridge.h/.m`)

- **Commit:** `02ee0e03bc357a44bdca6a3b65daf01ad3199f55`
- **Cross-Module Safety Checks (`VERIFIED_STATIC`):**
  1. **No Duplicate Hooks:** Zero method-swizzling or Substrate hooks on Unity methods; all reads/calls run on main thread (`runOnMainThreadSync:`) via `il2cpp_*` C APIs.
  2. **Non-Latching Delayed Init:** `ensureResolved` only sets `self.resolved = YES` once `hasSymbols && self.p_domain_get() != NULL`, reporting `WAITING_FOR_IL2CPP` until ready.
  3. **Object Lifetime & Null Guards:** `isUnityObjectAlive:` (`m_CachedPtr != NULL`), `InGameDataAdmin.isQuitting` (`0x159`), and `get_isDead()` (`0x53C5534`) prevent stale pointer dereferences and dead-player badge clobbering.
  4. **Overload & Signature Validation:** `findNonGenericUnityFindMethod:onObjectClass:` filters `!is_generic && param_count == 1 && param0 == System.Type`; `SendThrowItem(4)` checks `!is_generic && param_count == 4`.
  5. **Memory & Timer Safety:** Zero retain cycles (`__weak`/`__strong`), non-accumulating `2.0s` timer in `ShowAllPlayerRolesController`, `dealloc` cleanup in `AdsControlLifecycle.m`.
