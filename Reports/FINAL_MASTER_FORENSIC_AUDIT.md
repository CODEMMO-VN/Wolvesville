# FINAL MASTER FORENSIC AUDIT — WOLVESVILLE TOOLKIT

- **Baseline Commit:** `c2ba8b031b9754d86ac70f3ab93a7f21a3c0c3ea` (`00d31a84bbf5d7552cd736ce11529c88f1127ea8` with Prompt 05 report)
- **Branch:** `main` (`origin/main`)
- **Target IPA:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`)
- **UnityFramework `LC_UUID`:** `C7D3AED6-EC35-31EC-B0A9-D8678A884E79` (ARM64 Mach-O, Metadata v31)
- **Latest CI Build:** GitHub Actions Run `48265291374` (`completed` / `success`, commit `c2ba8b031b9754d86ac70f3ab93a7f21a3c0c3ea`)
- **Latest CI Artifact:** `AdsControl-iOS-ARM64-Theos` (Artifact ID `16263513937`, `319303` bytes, `Expired=False`)
- **Skills Applied:** `systematic-debugging`, `code-review-checklist`, `testing-patterns` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\`)

---

## 1. Audited Source Inventory

All `.h`, `.m`, `.mm`, `Makefile`, and test files in `Source/` and `Tests/` were audited:
- **Runtime:** `Il2CppRuntimeBridge.h/.m`
- **Multi-Channel Chat:** `MultiChannelChatModels.h/.m`, `MultiChannelChatRepository.h/.m`, `MultiChannelChatManager.h/.m`, `MultiChannelChatSectionView.h/.m`
- **Show All Player Roles:** `HiddenRolesModels.h/.m`, `HiddenRolesManager.h/.m`, `HiddenRolesPresenter.h/.m`, `HiddenRolesLogger.h/.m`, `HiddenRolesSectionView.h/.m`, `PlayerCardRoleRenderer.h/.m`, `ShowAllPlayerRolesController.h/.m`, `PlayerRoleRepository.h/.m`, `RoleDataValidator.h/.m`, `TestDataProvider.h/.m`, `MatchStateTracker.h/.m`
- **Spam Throw Item:** `MiscModels.h/.m`, `MiscSettings.h/.m`, `MiscManager.h/.m`, `MiscThrowItemController.h/.m`, `MiscSectionView.h/.m`
- **Ads Control, Shared UI & Lifecycle:** `AdsControlEntry.mm`, `AdsControlLifecycle.h/.m`, `AdsControlPanel.h/.m`, `AdsEntitlementService.h/.m`, `AdsStatusPresenter.h/.m`, `AdsDiagnosticLogger.h/.m`, `Makefile`, `Tests/static_audit.py`, `Tests/test_adscontrol_logic.py`

---

## 2. Root Causes Discovered & Repaired

| Defect | Root Cause | Fix & Commit |
|---|---|---|
| Active Channel Lock persistence leak | `MultiChannelChatManager.savePolicy` persisted `isChannelEnabled:` (which included temporary `lockedChannel`) instead of raw user toggle state | Added `rawToggleStateForChannel:` in `MultiChannelChatModels.h/.m` and used it in `savePolicy` (`1849b8c`, `c73f59b`) |
| `RoleCode` (`2..51`) vs `GangCode` (`2..13`) mismatch | `Il2CppRuntimeBridge.captureLiveMatchSnapshot` passed `PlayerData.roleCode` into `roleNameForGangCodeValue:`, misidentifying `Werewolf=2` as `Villager`, `Seer=5` as `Fool`, and `14..51` (`Villager=16`) as `Unknown` | Added `+roleNameForRoleCode:` (`TypeDefIndex: 5987`) in `HiddenRolesModels.h/.m` and updated `Il2CppRuntimeBridge.m` (`45016e1`) |
| Card identity & end-stage cleanup | `applyPlayerCardRoleIndicatorsWithAuthorizedRoles:` lacked `seat_<seatIdx>` fallback, lacked `playerId`/`pcPtr` check on `trackedCards`, and skipped cleanup on stage `8/10` | Added `seat_<seatIdx>` fallback, `playerId`/`pcPtr` validation, and `trackedCards` restore/clear on stage `8/10` (`45016e1`, `675a35f`) |
| Missing 11-step Throw Item trace & background stop | `MiscThrowItemController` logged only 1 summary line and `handleAppDidEnterBackground` did not stop active throw state | Added ordered Step 1–11 `THROW` logging (`ClientDispatch=SENT \| ServerResponse=AWAITING_RESPONSE_THROW_STUFF`) and background stop (`7606fcb`) |
| Background timer continuity for Show All Player Roles | `handleAppDidEnterBackground` did not pause `ShowAllPlayerRolesController` `liveSyncTimer` | Added `stopLiveSync` on background and resumed `showAllPlayerRoles` sync in `handleAppDidBecomeActive` (`c2ba8b0`) |

---

## 3. UI & Scope Preservation

- Header (`WOLVESVILLE TOOLKIT`), launcher, 5 tabs (`Dash`, `Set`, `Ads`, `Logs`, `TEST`), panel dimensions, spacing, and theme remain intact.
- Module logic remains isolated in dedicated managers/controllers/bridges rather than `AdsControlPanel.m`.
