# Complete Offset Verification (`Làng Sói-5.40.1196.ipa`)

- **Baseline Commit:** `02ee0e03bc357a44bdca6a3b65daf01ad3199f55`
- **UnityFramework UUID / Metadata:** `C7D3AED6-EC35-31EC-B0A9-D8678A884E79` (`cryptid=0`) / IL2CPP v31

## 1. Address Space & Representation Distinction

- **Metadata Token (`0x06xxxxxx` / `0x04xxxxxx`):** ECMA-335 token in `global-metadata.dat`; never used as an address.
- **MethodDef / FieldDef Index:** Zero-based table index in `global-metadata.dat` (`METHODS_OFFSET = 0x004F8AE8`, stride `36` bytes in v31; `FIELDS_OFFSET = 0x00FA6B08`, stride `12` bytes).
- **Native RVA / File Offset:** Offset from `__TEXT` (`vmaddr = 0x0`, `fileoff = 0x0`); all verified target methods reside in `__TEXT.il2cpp` (`0x23A7A84`..`0x6E8BEAC`).
- **ASLR Runtime Resolution:** `Il2CppRuntimeBridge.m` resolves all classes, fields, and methods dynamically at runtime via `dlopen`/`dlsym` `il2cpp_*` C APIs (`241` exported `il2cpp_*` symbols in `UnityFramework`), eliminating static ASLR slide dependence.
- **Object & Array Header Size:** `Il2CppObject` = `16` bytes on ARM64; `Il2CppArray` (`PlayerController_array` in `il2cpp.h`) header = `32` bytes (`il2cpp_array_object_header_size()`).
