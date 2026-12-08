# FINAL STATUS (`FINAL_STATUS.md`)

- **Windows Verification:** `PASS` (`static_audit.py`: `72/72`, `test_adscontrol_logic.py`: `6/6`, `build_manifest.json`: `OK`, `bash -n` on 5 `.sh` scripts: `OK`).
- **iOS Binary Build (`AdsControl.dylib`, `AdsControl.deb`):** `BLOCKED ON WINDOWS` — ready to build in 1 step via `.github/workflows/build-ios-adscontrol.yml` (`macos-latest`) or `bash Build/ios_build.sh` on macOS.
- **Original IPA (`Làng Sói-5.40.1196.ipa`):** Preserved intact (`SHA256: 1ABDB6CC1B731F14A061C6957744144340572792B4C99EC3CFAAF104CA517CBA`).
