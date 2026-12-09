# F-001 — REMOVE FIRST-NIGHT CURTAIN: IMPLEMENTATION REPORT

**Target:** Wolvesville `5.40.1196` (`UnityFramework` UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`)  
**Scope:** `F-001` only (`Remove First-Night Curtain`, presentation-layer only)  

---

## 1. Files Changed

- [Il2CppRuntimeBridge.h](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/Il2CppRuntimeBridge.h)
- [Il2CppRuntimeBridge.m](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/Il2CppRuntimeBridge.m)
- [MiscSettings.h](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/MiscSettings.h)
- [MiscSettings.m](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/MiscSettings.m)
- [MiscManager.h](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/MiscManager.h)
- [MiscManager.m](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/MiscManager.m)
- [MiscSectionView.m](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/MiscSectionView.m)
- [AdsControlPanel.m](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/AdsControlPanel.m)
- [AdsControlLifecycle.m](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Source/AdsControlLifecycle.m)
- [test_adscontrol_logic.py](file:///C:/Users/ADMIN/Downloads/GAME/TEST/Tests/test_adscontrol_logic.py)

---

## 2. Methods & Fields Used

| Symbol | Role in F-001 | Verification |
|---|---|---|
| `InGameDataAdmin.gameStage` | Guard chỉ chạy ở pha Night (`stage == 3`), bỏ qua `RolePick (2)` và `EndGame (8)` | `Il2CppRuntimeBridge.m` |
| `InGameDataAdmin.isQuitting` | Ngăn truy cập object khi rời trận | `Il2CppRuntimeBridge.m` |
| `InGameDataAdmin.lsPlayerController` | Danh sách `PlayerController` hiện tại trong trận (`_items`, `_size <= 32`) | `Il2CppRuntimeBridge.m` |
| `PlayerController._goCurtainFirstNight` (`0x40`) | Kiểm tra GameObject rèm còn sống & `get_activeSelf` trước khi ẩn | `Il2CppRuntimeBridge.m` |
| `PlayerController.HideCurtainFirstNight` (`0x53CF9D8`) | Ẩn `_goCurtainFirstNight` (`SetActive(false)`) và giữ nguyên `ActiveBackgroundFx(true)` (`0x53D22D0`) | `Il2CppRuntimeBridge.m` |

---

## 3. Hook / Lifecycle Flow

1. **Toggle ON/OFF:** `MiscSectionView` (`REMOVE 1ST-NIGHT CURTAIN` switch) → `MiscManager.setRemoveFirstNightCurtainEnabled:` → lưu `NSUserDefaults` (`kMiscRemoveCurtainKey`) và ghi log vào `AdsDiagnosticLogger` (`@"CURTAIN"`) + `ToolkitDebugManager` (`@"F001_CURTAIN"`).
2. **Runtime Execution:** Khi ON, `MiscManager` gọi `Il2CppRuntimeBridge.applyFirstNightCurtainRemovalWithEnabled:updatedCount:diagnosticDetail:` trên **Unity main thread** (`runOnMainThreadSync:`).
3. **Lifecycle Safety:**
   - Tự động dừng watcher khi `OFF`, `App Backgrounded` (`handleAppDidEnterBackground`), `stopActiveTestsForReason:`, hoặc `dealloc`.
   - Tự động kiểm tra lại khi `App Did Become Active` (`handleAppDidBecomeActive`).
   - Không giữ pointer `GameObject` qua các frame; kiểm tra `isUnityObjectAlive:` và `get_activeSelf` trước mỗi lần gọi `HideCurtainFirstNight`.

---

## 4. Verification Results

- **Static Audit (`python Tests/static_audit.py`):** `STATIC_AUDIT files=50 checks=227 errors=0` (**PASS**).
- **Unit & Regression Tests (`python Tests/test_adscontrol_logic.py`):** `Ran 58 tests in 0.027s — OK` (**PASS**, bao gồm `TestF001CurtainRemoval`).
- **ARM64 Build:** Môi trường Windows cục bộ không cài `make`/`clang` (`Theos`); build ARM64 thực hiện qua GitHub Actions workflow `.github/workflows/build-ios-adscontrol.yml` khi push lên `main`.
- **Runtime Test Status (Device):** **`NOT TESTED ON DEVICE`** — Chưa cài đặt `.dylib` lên iPhone thật trong phiên này. Toàn bộ test matrix (`First Night ON/OFF`, `Night 2+`, `Day transition`, `Reconnect`, `Match End`, `Repeated matches`) cần được xác minh trên thiết bị thật.

---

## 5. Known Limitations

- Vì `AdsControl` hỗ trợ sideload non-jailbreak (ESign) không dùng Substrate/Dobby inline hook, `MiscManager` dùng watcher nhẹ `1.0s` khi toggle ON để phát hiện thời điểm vào pha Night (`stage == 3`) và gọi `HideCurtainFirstNight` một lần cho các card có `_goCurtainFirstNight.activeSelf == YES`. Có thể có độ trễ tối đa ~1 giây khi vừa chuyển vào Night 1.
