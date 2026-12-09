# Ten-Pass Independent Re-Audit (`8377ea8eae21089791b25de916ce5e2cad9e047c`)

| Pass | Focus | Findings & Fixes | Evidence Level |
|---|---|---|---|
| 1. Architecture Pass | Module boundaries & dependencies | Clean separation (`AdsControlPanel` shell, `ShowAllPlayerRolesController`, `PlayerCardRoleRenderer`, `MiscThrowItemController`, `AdsEntitlementService`, `Il2CppRuntimeBridge`). Zero Voice/IdxTo refs. | `VERIFIED_SOURCE` |
| 2. Logic Pass | Business logic & guards | Found & fixed re-entrant refresh in `HiddenRolesManager.m` (`isRefreshing`) and `checkGeneration` guard in `AdsEntitlementService.m`. | `VERIFIED_SOURCE` / `VERIFIED_TEST` |
| 3. Data Flow Pass | Input -> Validation -> Output | Confirmed `PlayerData.roleCode <= 1` stays `SERVER_PROTECTED`; `ItemThrow` checks `owned > 0` + `SeatIndex`; `DataAdmin.IsAllowShowInterstitialAds` separated from `RemoveAds`. | `VERIFIED_SOURCE` |
| 4. IL2CPP Pass | 16 target methods | Tokens, MethodDef indices, param counts, RVAs, and ARM64 prologues verified against `UnityFramework` & `global-metadata.dat` v31. | `VERIFIED_BINARY` |
| 5. Field Layout Pass | 28 target fields | `FieldIndex`, tokens, offsets, and `il2cpp.h` `PlayerController_array` (`32`-byte hdr) & `ItemThrow_Fields` verified. | `VERIFIED_BINARY` |
| 6. Runtime Pass | Bridge states & init | `ensureResolved` non-latching + 10 `Il2CppBridgeState`s verified statically; live iPhone runtime `BLOCKED`. | `VERIFIED_SOURCE` / `BLOCKED` |
| 7. Memory Pass | Retain cycles & lifetimes | `__weak`/`__strong` in all blocks, `m_CachedPtr` checks, `dealloc` cleanup verified. | `VERIFIED_STATIC` |
| 8. Concurrency Pass | Threads, timers & races | Fixed `liveSyncRequested` timer race in `ShowAllPlayerRolesController.m`, `isRefreshing` in `HiddenRolesManager.m`, and `checkGeneration` in `AdsEntitlementService.m`. | `VERIFIED_SOURCE` / `VERIFIED_TEST` |
| 9. Regression Pass | Cross-module isolation | `static_audit.py` (`248` checks, `0` errors) and `38` unit/regression tests pass after final edit. | `VERIFIED_STATIC` / `VERIFIED_TEST` |
| 10. Adversarial Review Pass | Independent edge-case hunt | Physical iPhone live execution & screenshots remain `BLOCKED` (no device attached); all locally reproducible source/concurrency defects resolved. | `BLOCKED` (Device) |
