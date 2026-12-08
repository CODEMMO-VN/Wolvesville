# REAL RUNTIME INTEGRATION REPORT
**Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST`  
**Code Commit:** `7b52ad1` (`origin/main`)  
**Verified ARM64 CI Build:** GitHub Actions Run `48124337794` (`status=completed`, `conclusion=success`, artifact `AdsControl-iOS-ARM64-Theos`, `272,553` bytes)

---

## 1. Runtime Paths Connected (`7b52ad1`)
- **Match & Roster & Roles:** `UnityFramework (IL2CPP C API)` → `Il2CppRuntimeBridge.captureLiveMatchSnapshot` (`InGameDataAdmin`, `MatchingData`, `lsPlayerController`, `PlayerController`, `PlayerData`) → `TestDataProvider` → `RoleDataValidator` → `PlayerRoleRepository` → `HiddenRolesManager` → `HiddenRolesSectionView` (`NSTimer` 2.5s auto-refresh while open).
- **Ads Diagnostics:** `UnityFramework (IL2CPP C API)` → `Il2CppRuntimeBridge.captureLiveAdsDiagnostics` (`DataAdmin.IsAllowShowInterstitialAds`, `Helios.Ads.AdsManager.IsAdsAvailable`) → `AdsEntitlementService` → `AdsControlPanel` (`Ads` tab).

## 2. Verification Summary
- **Static Audit:** `python Tests/static_audit.py` → `STATIC_AUDIT files=58 checks=251 errors=0` (**PASS**).
- **Unit & Integration Logic Tests:** `python Tests/test_adscontrol_logic.py` → `Ran 30 tests in 0.002s OK` (**PASS**).
- **ARM64 Build:** Run `48124337794` (`7b52ad1`) → `conclusion=success`, artifact `AdsControl-iOS-ARM64-Theos` (`272,553` bytes) (**PASS**).
- **Physical iPhone Verification:** **NOT TESTED** — cần tải artifact từ `https://github.com/CODEMMO-VN/Wolvesville/actions/runs/48124337794` để cài đặt và xác minh trực tiếp trên iPhone đang mở trận đấu.
