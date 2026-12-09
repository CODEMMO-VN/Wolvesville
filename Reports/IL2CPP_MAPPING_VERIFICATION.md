# IL2CPP Mapping Verification (Shared Bridge & All Modules)

- **Metadata & Binary Identity (`VERIFIED_BINARY`):** `UnityFramework` SHA-256 `550d98de45619c72888a167a4ef3ccdfafb03eac79e9942372cb7adeff62e9b9` (`UUID C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, `cryptid=0`); `global-metadata.dat` v31 SHA-256 `e6afa254b83ee61d5dfd264a26afb28f330fff58297cfa710563339b8e5759ee`.
- **CSV Integrity (`VERIFIED_BINARY`):** `28,646` types, `116,557` fields, `193,119` methods, `904` target method mappings with `0` `0xffffffff` tokens and `0` unresolved concrete methods (`Tools/extract_il2cpp_mappings.py` fixed for v31 36-byte `Il2CppMethodDefinition`).
- **ASLR & Runtime Resolution (`VERIFIED_STATIC`):** All classes, fields, and methods resolve dynamically via `il2cpp_*` C APIs (`dlopen`/`dlsym`); `ensureResolved` no longer caches failure before `il2cpp_domain_get() != NULL` and exposes all 10 `Il2CppBridgeState`s (`NOT_INITIALIZED`..`EXECUTION_CONFIRMED`).
