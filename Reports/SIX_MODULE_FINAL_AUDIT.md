# SIX MODULE FINAL AUDIT
**Commit:** `5c0a772` | **Static Audit:** `241 checks, 0 errors` | **Unit/Logic Tests:** `29 passed`

| Module | Source & Architecture | Isolated Test Harness | Live Game / Staging |
|---|---|---|---|
| **A. Ads Control** | `AdsEntitlementService.m`, `AdsStatusPresenter.m` (`PASS`) | `runIsolatedTestScenario:` (`AdsTestScenario`, `PASS`) | `BLOCKED` (No Ads Test API; `RemoveAds` never spoofed) |
| **B. Hidden Roles** | `HiddenRolesManager.m`, `TestDataProvider.m`, `RoleDataValidator.m`, `PlayerRoleRepository.m`, `HiddenRolesSectionView.m` (`PASS`) | `SERVER_PROTECTED` + 12 `GangCode`s + match-end purge (`PASS`) | `BLOCKED` (No `WolvesvilleAuthorizedTestFeedURL` & staging accounts) |
| **C. Voice When Dead** | `MiscVoiceWhenDeadController.m`, `MiscManager.m` (`PASS`) | `evaluateTestScenarioWithPlayerDead:hasSfuToken:roomChannel:` (`PASS`) | `BLOCKED` (No staging SFU bridge) |
| **D. Voice When Muted** | `MiscVoiceWhenMutedController.m`, `MiscManager.m` (`PASS`) | `evaluateMuteScenarioWithLocalMicOff:peerMuted:moderationMuted:connectionOnline:` (`PASS`) | `BLOCKED` (No staging SFU bridge) |
| **E. IdxTo (`seatIdxTo`)** | `MiscIdxToController.m`, `MiscSettings.m` (`PASS`) | `1..16` clamping & `throwItemController` detail sync (`PASS`) | `BLOCKED` (Awaits staging `SendThrowItem` consumer) |
| **F. Throw Item** | `MiscThrowItemController.m`, `HiddenRolesManager.onMatchEnded`, `AdsControlLifecycle.dealloc` (`PASS`) | `evaluateThrowSequenceWithOwned:quantity:cooldownSeconds:...` (`<=5`, `>=1.0s`, `PASS`) | `BLOCKED` (No staging Throw API) |
