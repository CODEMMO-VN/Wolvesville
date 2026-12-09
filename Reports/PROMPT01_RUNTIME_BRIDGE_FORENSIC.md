# PROMPT 01 — EXTREME IL2CPP RUNTIME BRIDGE FORENSIC & REPAIR

**Target Binary:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, v`5.40.1196`, ARM64 `UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, IL2CPP Metadata v31)  
**Commit:** `ebf7d15d0e20e022c5c1e34f39bc1367325f677c` (`main`)  
**CI Build:** GitHub Actions Run `48262382702` (`completed` / `success`), Artifact `16263157939` (`AdsControl-iOS-ARM64-Theos`, `316,559` bytes)  
**Skills Applied:** `thorough-coder`, `verify-changes` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\`)

---

## 1. Source Inventory & Caller/Callee Map

- **Bridge Files:** `Source/Il2CppRuntimeBridge.h` (`90` lines), `Source/Il2CppRuntimeBridge.m` (`1,442` lines).
- **Direct Callers:**
  - `TestDataProvider.m` → `captureLiveMatchSnapshot`
  - `AdsEntitlementService.m` → `captureLiveAdsDiagnostics`
  - `PlayerCardRoleRenderer.m` → `applyPlayerCardRoleIndicatorsWithAuthorizedRoles:trackedCards:`, `clearTrackedPlayerCardRoleIndicators:`
  - `MiscThrowItemController.m` → `inspectOrExecuteThrowItemWithEnabled:targetSeatIndex:executeSingleAuthorizedThrow:`
  - `MultiChannelChatManager.m` → `captureLiveChatSnapshotWithAllowedChannelMask:applyFilter:`, `clearTrackedChatHandles`

---

## 2. Exported IL2CPP API & Binary Verification (`VERIFIED_BINARY`)

All resolved `dlsym` symbols exist as external exports (`ext=True`) in `UnityFramework` (`LC_SYMTAB`):
- Core: `il2cpp_domain_get`, `il2cpp_domain_get_assemblies`, `il2cpp_assembly_get_image`, `il2cpp_class_from_name`, `il2cpp_class_get_type`, `il2cpp_type_get_object`, `il2cpp_class_get_field_from_name`, `il2cpp_field_get_value`, `il2cpp_field_set_value`, `il2cpp_class_get_method_from_name`, `il2cpp_runtime_invoke`, `il2cpp_object_unbox`, `il2cpp_string_chars`, `il2cpp_string_length`, `il2cpp_string_new`, `il2cpp_array_length`, `il2cpp_array_object_header_size` (`0x78691c`: `mov w0, #0x20; ret`), `il2cpp_object_get_class`, `il2cpp_class_get_methods`, `il2cpp_method_get_name`, `il2cpp_method_get_param_count`, `il2cpp_method_get_param`, `il2cpp_method_is_generic`, `il2cpp_class_from_type`.
- 64-bit GCHandle: `il2cpp_gchandle_new` (`0x78686c`), `il2cpp_gchandle_get_target` (`0x7868c4` → `0x78a95c`), `il2cpp_gchandle_free` (`0x786910` → `0x78ab1c`) — all use 64-bit `uintptr_t` (`and x22, x0, #0xffffffffffffe000`).
- Thread Safety: `il2cpp_thread_current` (`0x786a7c`), `il2cpp_thread_attach` (`0x786a80`).

Method & field matrices match `Reports/COMPLETE_METHOD_OFFSET_VERIFICATION.md` (`16` methods) and `Reports/COMPLETE_FIELD_OFFSET_VERIFICATION.md` (`33` fields) with zero mismatches (`VERIFIED_BINARY`).

---

## 3. 10-State Machine & Safety Fixes Applied (`ebf7d15`)

All 10 states (`NOT_INITIALIZED`, `WAITING_FOR_IL2CPP`, `CLASS_NOT_FOUND`, `METHOD_NOT_FOUND`, `FIELD_NOT_FOUND`, `SIGNATURE_MISMATCH`, `INVALID_OBJECT`, `RUNTIME_READY`, `EXECUTION_FAILED`, `EXECUTION_CONFIRMED`) are explicitly enforced:
1. **`captureLiveChatSnapshotWithAllowedChannelMask:`:** Now sets `Il2CppBridgeStateClassNotFound`, `Il2CppBridgeStateMethodNotFound`, `Il2CppBridgeStateSignatureMismatch`, `Il2CppBridgeStateExecutionFailed`, and `Il2CppBridgeStateExecutionConfirmed`; aborts `Add` loop immediately if `addExc != NULL` instead of calling `Reload()` on a partial list.
2. **`invokeVoidMethod:` / `invokeObjectMethod:` / `setGameObject:active:`:** Propagate missing method (`Il2CppBridgeStateMethodNotFound`) and managed exceptions (`Il2CppBridgeStateExecutionFailed`) instead of swallowing errors.
3. **Runtime Safety:** `ensureIl2CppThreadAttached` guards every `runOnMainThreadSync:` block; `RolePick` (`Stage <= 2`) UI mutation deferral protects `Reload()` and `ShowRevealRoleUI()`.

---

## 4. Verification Summary

- **Static Audit:** `VERIFIED_STATIC` (`STATIC_AUDIT files=64 checks=285 errors=0`).
- **Unit & Forensic Tests:** `VERIFIED_TEST` (`Ran 52 tests in 0.030s — OK`).
- **ARM64 CI Build:** `VERIFIED_STATIC` (`Run 48262382702`, `Artifact 16263157939`, `316,559` bytes).
- **Live Device Runtime:** `BLOCKED` (awaiting physical iPhone verification with Artifact `16263157939`).
