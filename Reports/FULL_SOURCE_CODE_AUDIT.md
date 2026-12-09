# FULL SOURCE CODE AUDIT REPORT

**Baseline Commit:** `4c191a0` (`main`) | **CI Build:** Run `48258166883`, Artifact `16262260359` (`8cad5e6`)  
**Total Files Inventoried & Audited:** **69** (`64` in `Source/`, `2` in `Tests/`, `1` in `Tools/`, `1` in `.github/workflows/`, `Makefile`).

## 1. Source Inventory & Module Breakdown

| Subsystem | Files | Responsibility | Status |
|---|---|---|---|
| **Entry & Lifecycle** | `AdsControlEntry.mm`, `AdsControlLifecycle.h/.m` | Dylib constructor, UIWindow attach, observers, lifecycle teardown | `VERIFIED_SOURCE` / `VERIFIED_STATIC` |
| **Shared UI & Theme** | `AdsOverlayTheme.h/.m`, `AdsFloatingLauncher.h/.m`, `AdsFloatingDragHandler.h/.m`, `AdsFloatingPositionStore.h/.m`, `AdsControlPanel.h/.m`, `AdsLogoData.h` | Floating launcher, drag/safe-area clamp, 5-tab panel (`Dash`, `Set`, `Ads`, `Logs`, `TEST`) | `VERIFIED_SOURCE` / `VERIFIED_STATIC` |
| **Ads Diagnostics** | `AdsEntitlementService.h/.m`, `AdsStatusPresenter.h/.m`, `AdsDiagnosticLogger.h/.m` | Read-only `DataAdmin` & `Helios.Ads.AdsManager` diagnostics + ring-buffer logger | `VERIFIED_SOURCE` / `VERIFIED_STATIC` / `VERIFIED_TEST` |
| **IL2CPP Bridge** | `Il2CppRuntimeBridge.h/.m` | Exported `il2cpp_*` resolution, thread attach, 64-bit `uintptr_t` `GCHandle`s, stage-guarded runtime calls | `VERIFIED_SOURCE` / `VERIFIED_BINARY` / `VERIFIED_TEST` |
| **Multi-Channel Chat** | `MultiChannelChatModels.h/.m`, `MultiChannelChatRepository.h/.m`, `MultiChannelChatManager.h/.m`, `MultiChannelChatSectionView.h/.m` | 5-channel toggle filter (`Public=2`, `Werewolves=3`, `InJail=4`, `InBed=5`, `Hell=6`), Active Channel Lock, deduped repo | `VERIFIED_SOURCE` / `VERIFIED_STATIC` / `VERIFIED_TEST` |
| **Show All Player Roles** | `HiddenRolesModels.h/.m`, `HiddenRolesLogger.h/.m`, `HiddenRolesManager.h/.m`, `HiddenRolesPresenter.h/.m`, `HiddenRolesSectionView.h/.m`, `HiddenRolesTestService.h/.m`, `MatchStateTracker.h/.m`, `PlayerRoleRepository.h/.m`, `RoleDataValidator.h/.m`, `TestDataProvider.h/.m`, `PlayerCardRoleRenderer.h/.m`, `ShowAllPlayerRolesController.h/.m` | Per-player authorized/live role tracking and in-game `PlayerController` card badge rendering | `VERIFIED_SOURCE` / `VERIFIED_STATIC` / `VERIFIED_TEST` |
| **Spam Throw Item** | `MiscModels.h/.m`, `MiscSettings.h/.m`, `MiscThrowItemController.h/.m`, `MiscManager.h/.m`, `MiscSectionView.h/.m` | Target seat clamping (`1..16`), client cooldown (`>=1.0s`), `SendThrowItem` validation & single-shot dispatch | `VERIFIED_SOURCE` / `VERIFIED_STATIC` / `VERIFIED_TEST` |
| **Build & Tests** | `Makefile`, `.github/workflows/build-ios-adscontrol.yml`, `Tests/static_audit.py`, `Tests/test_adscontrol_logic.py`, `Tools/extract_il2cpp_mappings.py` | ARM64 Theos build, static checks (`285` checks), `51` unit/forensic tests | `VERIFIED_STATIC` / `VERIFIED_TEST` |

## 2. Conclusion
All `69` project files were inspected. No unguarded blocks, missing observer removals, or duplicate source registrations exist (`STATIC_AUDIT files=64 checks=285 errors=0`).
