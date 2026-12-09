# IL2CPP RUNTIME BRIDGE AUDIT

- **Code Commit:** `269b8c4412ccd560ea117610d6a05a94273b74cf`
- **Target Binary:** `UnityFramework` (`0xFEEDFACF` ARM64, `LC_UUID: C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, Metadata v31)

## Audited Runtime Controls (`Source/Il2CppRuntimeBridge.m`)
1. **Initialization & Thread Attachment:** `ensureResolved` resolves `il2cpp_*` symbols from `RTLD_DEFAULT` / `UnityFramework` and checks `il2cpp_domain_get() != NULL`; `runOnMainThreadSync:` dispatches synchronously on main thread with `ensureIl2CppThreadAttached`.
2. **Overload & Signature Validation:** `findNonGenericUnityFindMethod:onObjectClass:` rejects generic overloads of `FindObjectOfType` / `FindObjectsOfType` and verifies 1-arg `System.Type`; `SendThrowItem` (4 args) and `Clear`/`Add`/`Reload` verify non-generic & exact parameter counts.
3. **Object & GCHandle Safety:** `isUnityObjectAlive:` verifies `UnityEngine.Object.m_CachedPtr != NULL`; `trackedChatRowHandles` uses 64-bit `uintptr_t` handles freed on match change, background, and `dealloc`.
4. **Module Isolation & Diagnostics:** Bridge failures emit `CLASS_NOT_FOUND`, `METHOD_NOT_FOUND`, `EXECUTION_FAILED`, or `WAITING_FOR_IL2CPP` to `ToolkitDebugManager` without affecting unrelated modules.
