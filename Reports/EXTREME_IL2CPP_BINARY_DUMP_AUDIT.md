# EXTREME IL2CPP BINARY & DUMP AUDIT REPORT

**IPA:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa`  
**Bundle ID / Version:** `com.Heallios.WerewolvesVoiceOnline` / `5.40.1196`  
**UnityFramework:** Mach-O ARM64, UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, `cryptid = 0`  
**Metadata:** `global-metadata.dat` v31 (`Perfare/Il2CppDumper v6.7.46`)

## 1. Exported IL2CPP C API Symbols Verified in `UnityFramework` (`LC_SYMTAB`)
- `il2cpp_domain_get`, `il2cpp_domain_get_assemblies`, `il2cpp_assembly_get_image` (`ext=True`)
- `il2cpp_class_from_name`, `il2cpp_class_get_field_from_name`, `il2cpp_class_get_method_from_name`, `il2cpp_class_get_methods` (`ext=True`)
- `il2cpp_field_get_value`, `il2cpp_field_set_value`, `il2cpp_runtime_invoke` (`ext=True`)
- `il2cpp_array_length`, `il2cpp_array_object_header_size` (`0x78691c`: `mov w0, #0x20; ret`) (`ext=True`)
- `il2cpp_gchandle_new` (`0x78686c`), `il2cpp_gchandle_get_target` (`0x7868c4` → `0x78a95c`), `il2cpp_gchandle_free` (`0x786910` → `0x78ab1c`) — **64-bit `uintptr_t` (`and x22, x0, #0xffffffffffffe000`)** (`ext=True`)
- `il2cpp_thread_current` (`0x786a7c`), `il2cpp_thread_attach` (`0x786a80`) (`ext=True`)

## 2. Binary Consistency Status
All RVAs, tokens, MethodDef indices, Field indices, and ARM64 prologues in `dump.cs`, `script.json`, `il2cpp_methods.csv`, `il2cpp_fields.csv`, and `UnityFramework` match `5.40.1196` (`VERIFIED_BINARY`).
