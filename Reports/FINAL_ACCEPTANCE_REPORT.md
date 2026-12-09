# Final Acceptance Report (`Làng Sói-5.40.1196.ipa`)

- **Current Source Commit:** `02ee0e03bc357a44bdca6a3b65daf01ad3199f55` (followed by this report commit on `main`)
- **Latest Verified CI Artifact:** Run `48248323124` (`Build AdsControl iOS (ARM64)`), `AdsControl-iOS-ARM64-Theos` (`279,642` bytes, `arm64`, `conclusion=success`)
- **Verified Mappings:** All `16` target methods and `28` target fields across `Show All Player Roles`, `Spam Throw Item`, `Ads Control`, and `Il2CppRuntimeBridge` are **VERIFIED_BINARY** against `UnityFramework` (`C7D3AED6-EC35-31EC-B0A9-D8678A884E79`) and `global-metadata.dat` v31.
- **Unresolved Mappings:** `0` among the `16` methods / `28` fields used by the active modules (`0` `0xffffffff` tokens in `904` target method CSV rows).
- **Source Defects Fixed Earlier & Verified:**
  1. Metadata v31 36-byte `Il2CppMethodDefinition` unpack in `Tools/extract_il2cpp_mappings.py`
  2. `UnityEngine.Object` non-generic overload disambiguation
  3. `InGameDataAdmin.lsPlayerController` `PlayerController[]` (`Il2CppArray*`) vs `List<T>`
  4. `TimeSystem.Stage` 1-based enum mapping (`1..10`)
  5. `AdsManager.IsAdsAvailable(AdType)` 1-arg enum call + `AdsEntitlementService` policy vs `RemoveAds` separation
  6. `ShowAllPlayerRolesController` multi-match timer retention (`restoreCardIndicatorsOnMatchEnd`) + dead-player `get_isDead()` restoration guard
  7. `Il2CppRuntimeBridge.ensureResolved` non-latching early-init fix + `10` `Il2CppBridgeState`s + `SendThrowItem(4)` signature check
- **Static & Unit/Contract Tests:** `STATIC_AUDIT files=56 checks=248 errors=0`, `Ran 37 tests OK` (**VERIFIED_STATIC**).
- **Physical iPhone Verification:** `PHYSICAL_DEVICE_VERIFICATION = BLOCKED` (no physical iOS device connected in workspace). On-device dylib loading, live player-card fixture screenshots, live `SendThrowItem`/`ResponseThrowStuff` server round-trip, and live `SdkInit`/`Loading`/`PolicyAllow` captures remain **UNVERIFIED**.
