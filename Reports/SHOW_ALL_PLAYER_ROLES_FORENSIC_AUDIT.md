# Show All Player Roles — Forensic Audit (`5.40.1196`)

- **Commit:** `02ee0e03bc357a44bdca6a3b65daf01ad3199f55` | **UnityFramework UUID:** `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`
- **Architecture:** `HiddenRolesSectionView.m` (toggle-only TEST tab) -> `HiddenRolesManager.m` -> `ShowAllPlayerRolesController.m` (`2.0s` timer) -> `PlayerCardRoleRenderer.m` -> `Il2CppRuntimeBridge.m` -> `PlayerController.ShowRevealRoleUI()` (`0x53CCC68`).
- **Verification Levels:**
  - Binary mapping: `VERIFIED_BINARY`
  - Static integration & 20-pt / 10-player fixture tests: `VERIFIED_STATIC` (`37` tests pass)
  - Physical-device rendering & screenshots: `BLOCKED` (`PHYSICAL_DEVICE_VERIFICATION = BLOCKED`, no physical iPhone in workspace)
