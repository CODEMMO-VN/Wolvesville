# MODULE VERIFICATION MATRIX
**Commit:** `5c0a772` | **CI Run:** `48119869189` (`259,000` bytes)

| Module | Implemented | Unit Tested | Integration Tested | Build Verified | Device Verified | In-Game Verified | Status |
|---|---|---|---|---|---|---|---|
| **SharedCore / SharedUI / Diagnostics** (`AdsControlPanel`, `AdsControlLifecycle`, `AdsOverlayTheme`, `AdsFloatingLauncher`, `AdsFloatingDragHandler`, `AdsFloatingPositionStore`, `AdsDiagnosticLogger`) | YES | YES (`29` tests) | YES (internal wiring) | YES (`48119869189`) | NOT TESTED | NOT TESTED | **PARTIAL** (Device pending) |
| **AdsModule** (`AdsEntitlementService`, `AdsStatusPresenter`) | YES | YES (`AdsTestScenario`) | BLOCKED (No Ads Test API) | YES (`48119869189`) | NOT TESTED | BLOCKED | **BLOCKED** (External API) |
| **HiddenRolesModule** (`HiddenRolesModels`, `TestDataProvider`, `RoleDataValidator`, `PlayerRoleRepository`, `MatchStateTracker`, `HiddenRolesPresenter`, `HiddenRolesManager`, `HiddenRolesSectionView`) | YES | YES (`12` GangCodes, `SERVER_PROTECTED`, purge) | BLOCKED (No Test Feed URL) | YES (`48119869189`) | NOT TESTED | BLOCKED | **BLOCKED** (External Feed) |
| **VoiceModule** (`MiscVoiceWhenDeadController`, `MiscVoiceWhenMutedController`) | YES | YES (Dead/SFU + 4-way Mute matrix) | BLOCKED (No Staging SFU) | YES (`48119869189`) | NOT TESTED | BLOCKED | **BLOCKED** (Staging SFU) |
| **IdxToModule** (`MiscIdxToController`, `MiscSettings`) | YES | YES (`1..16` clamp & active detail sync) | PARTIAL (bound to `MiscThrowItemController`) | YES (`48119869189`) | NOT TESTED | BLOCKED | **PARTIAL / BLOCKED** |
| **ThrowItemModule** (`MiscThrowItemController`, `MiscManager`, `MiscSectionView`) | YES | YES (ownership, qty, cooldown, burst<=5, match-end stop) | BLOCKED (No Staging Throw API) | YES (`48119869189`) | NOT TESTED | BLOCKED | **BLOCKED** (Staging Throw) |
