# Final Acceptance Matrix — Zero-Guess Verification

| Module / Area | Static & Binary | Unit / Contract Tests | ARM64 CI Build | Physical iPhone Runtime | Overall Status |
|---|---|---|---|---|---|
| **Show All Player Roles** | `VERIFIED_BINARY` (`0x53CCC68`, `0xC8`, `0xD0`, `0x30`, `0x38`, `0x458`, `0x51ADD34`) | `VERIFIED_STATIC` (`37` tests incl. 10-player fixture, death, match reset) | `VERIFIED_STATIC` | `BLOCKED` (No physical iPhone) | **READY FOR DEVICE TEST** |
| **Spam Throw Item** | `VERIFIED_BINARY` (`0x557EA50`, `0x557E104`, `0x575FCAC`, `0x118`) | `VERIFIED_STATIC` (11 diag codes, ownership, 1s cooldown, signature check) | `VERIFIED_STATIC` | `BLOCKED` (No physical iPhone) | **READY FOR DEVICE TEST** |
| **Ads Control** | `VERIFIED_BINARY` (`0x59D78E0`, `0x59BA8D4`, `0x59B6310`, `_loadInFlight`) | `VERIFIED_STATIC` (policy vs RemoveAds vs SDK init/loading separation) | `VERIFIED_STATIC` | `BLOCKED` (No physical iPhone) | **READY FOR DEVICE TEST** |
| **Shared IL2CPP Bridge** | `VERIFIED_BINARY` (23 exported `il2cpp_*` symbols) | `FIXED_AND_RETESTED` (`ensureResolved` non-latching + 10 `Il2CppBridgeState`s) | `VERIFIED_STATIC` | `BLOCKED` (No physical iPhone) | **READY FOR DEVICE TEST** |
| **Removed Modules (Voice/IdxTo)** | `VERIFIED_STATIC` (`0` dangling refs in `Source/` & `Makefile`) | `VERIFIED_STATIC` | `VERIFIED_STATIC` | N/A | **VERIFIED_STATIC** |
