# HIDDEN ROLES RUNTIME VALIDATION REPORT
**Project:** `TEST` (`AdsControl.dylib` — Làng Sói 5.40.1196)  
**Target Integration:** `AdsControl` Dark Glass Menu — 5th Tab (`TEST`)

---

## 1. Verification Matrix (No Unverified Claims)

| Layer | Status | Evidence |
|---|---|---|
| **SOURCE IMPLEMENTED** | **VERIFIED** | 7-module architecture (`HiddenRolesModels`, `HiddenRolesLogger`, `RoleDataValidator`, `PlayerRoleRepository`, `MatchStateTracker`, `TestDataProvider`, `HiddenRolesPresenter`, `HiddenRolesManager`) integrated into `AdsControlPanel.h/.m`, `AdsControlLifecycle.m`, `Makefile`, `Build/build_manifest.json`, `Build/build_adscontrol.sh`. |
| **UNIT TESTED** | **VERIFIED** | `python Tests/static_audit.py` (`files=38 checks=164 errors=0`) and `python Tests/test_adscontrol_logic.py` (`Ran 18 tests in 0.001s OK`, covering empty list, missing/unknown role, invalid data, stale timestamp, match mismatch, duplicate upsert, session change purge, match End state, player leave, app restart, network error, 200-player search filter). |
| **INTEGRATION TESTED** | **PARTIAL / BLOCKED** | UI & lifecycle wiring verified by static audit; live HTTP/JSON integration against Wolvesville test server is **BLOCKED: NO AUTHORIZED ROLE DATA SOURCE**. |
| **CI BUILD (ARM64 Theos)** | **VERIFIED** | GitHub Actions run `48105083626` (commit `391f38e`): `status=completed`, `conclusion=success`, artifact `AdsControl-iOS-ARM64-Theos` (`226,175` bytes). |
| **DEVICE TESTED** | **BLOCKED** | Đã có artifact `AdsControl-iOS-ARM64-Theos` mới nhất từ CI (`48105083626`), nhưng chưa cài và chạy kiểm thử trực tiếp trên iPhone thật. |
| **REAL TEST SESSION VERIFIED** | **BLOCKED** | **BLOCKED: NO AUTHORIZED ROLE DATA SOURCE** and no physical iPhone test session executed. |

---

## 2. Phase 8 Acceptance Checklist

- [ ] Có nguồn dữ liệu vai trò được cấp phép (`BLOCKED`)
- [ ] Provider nhận được dữ liệu thực từ nguồn đó (`BLOCKED`)
- [ ] Dữ liệu được xác minh từ nguồn thực (`BLOCKED`; logic validator đã unit-tested)
- [ ] Có nhiều người chơi trong phiên test (`BLOCKED`)
- [ ] Hiển thị đúng danh tính người chơi theo dữ liệu được phép (`BLOCKED` trên máy thật)
- [ ] Hiển thị đúng role (`BLOCKED` trên máy thật)
- [x] Không hiển thị dữ liệu cũ khi đổi `matchId` (logic đã triển khai & unit-tested)
- [ ] Cập nhật đúng khi dữ liệu thay đổi trong phiên thực (`BLOCKED`)
- [x] Reset đúng khi trận kết thúc / `Clear Session` (logic đã triển khai & unit-tested)
- [x] Không trộn dữ liệu giữa các trận (logic đã triển khai & unit-tested)
- [ ] UI hoạt động trên iPhone (`BLOCKED`)
- [x] Không ảnh hưởng các tab AdsControl khác (`Dash`, `Set`, `Ads`, `Logs` giữ nguyên cấu trúc)
