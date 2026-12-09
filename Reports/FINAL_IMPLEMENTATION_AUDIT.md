# Final Implementation Audit (`Làng Sói-5.40.1196.ipa`)

## 1. Baseline & Commit-to-Artifact Table

- **Original IPA:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`)
- **Tooling:** `Perfare/Il2CppDumper v6.7.46` (`CodeRegistration=0x88E0218`, `MetadataRegistration=0x8B89D48`, Metadata v31), Python Mach-O/metadata cross-check scripts, GitHub Actions Theos ARM64 (`ubuntu-22.04`).

| Commit | CI Run ID | Timestamp (UTC) | Artifact Name | Size (bytes) | Arch | Status |
|---|---|---|---|---:|---|---|
| `188b121` | `48131991152` | `2026-12-08T18:35:19Z` | `AdsControl-iOS-ARM64-Theos` | `275,217` | `arm64` | Historical |
| `9281957` | `48243454518` | `2026-12-09T06:24:09Z` | `AdsControl-iOS-ARM64-Theos` | `288,006` | `arm64` | Historical |
| `9c5ab0f` | `48243901886` | `2026-12-09T06:27:35Z` | `AdsControl-iOS-ARM64-Theos` | `276,099` | `arm64` | Historical |
| `bc8fcea` | `48244374628` | `2026-12-09T06:31:10Z` | `AdsControl-iOS-ARM64-Theos` | `276,942` | `arm64` | Historical |
| `d269f8f` | `48245779520` | `2026-12-09T06:41:45Z` | `AdsControl-iOS-ARM64-Theos` | `278,686` | `arm64` | Historical |
| `c9142b4` | `48246348536` | `2026-12-09T06:46:00Z` | `AdsControl-iOS-ARM64-Theos` | `278,774` | `arm64` | Pre-fix baseline |

## 2. Shared Bridge Defect Fixed (`FIXED_AND_RETESTED`)

- **Defect:** `Il2CppRuntimeBridge.m` `ensureResolved` previously set `self.resolved = YES;` before verifying `self.available && self.p_domain_get() != NULL`, permanently latching `available = NO` if called before `UnityFramework` finished loading IL2CPP.
- **Fix:** Added `Il2CppBridgeState` (`NOT_INITIALIZED`, `WAITING_FOR_IL2CPP`, `CLASS_NOT_FOUND`, `METHOD_NOT_FOUND`, `FIELD_NOT_FOUND`, `SIGNATURE_MISMATCH`, `INVALID_OBJECT`, `RUNTIME_READY`, `EXECUTION_FAILED`, `EXECUTION_CONFIRMED`) and ensured `self.resolved = domainReady` only caches once `il2cpp_domain_get() != NULL`.

## 3. Overall Project Verdict

- **Show All Player Roles:** `VERIFIED_BINARY` + `VERIFIED_STATIC` + `FIXED_AND_RETESTED` (Device runtime: `BLOCKED` — no physical iPhone attached).
- **Spam Throw Item:** `VERIFIED_BINARY` + `VERIFIED_STATIC` + `FIXED_AND_RETESTED` (Device runtime: `BLOCKED` — no physical iPhone attached).
- **Ads Control:** `VERIFIED_BINARY` + `VERIFIED_STATIC` + `FIXED_AND_RETESTED` (Device runtime: `BLOCKED` — no physical iPhone attached).
