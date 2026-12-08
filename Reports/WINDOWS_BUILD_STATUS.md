# WINDOWS BUILD STATUS & iOS READINESS

| Tool | Required | Found | Version | Status |
|---|---|---|---|---|
| PowerShell | Yes (Windows) | Yes | `5.1.26100.9818` | `PASS` |
| Python | Yes (Tests/Audit) | Yes | `3.13.5` | `PASS` |
| Git | Optional | Yes | `2.54.0.windows.1` | `PASS` |
| Ninja | Optional | Yes | `1.13.0` | `PASS` |
| Unity Editor | Optional (C# only) | No | N/A | `MISSING (Optional)` |
| clang | Yes (iOS dylib) | No | N/A | `BLOCKED` |
| CMake | Optional | No | N/A | `MISSING (Optional)` |

- **Ready for macOS Handover:** `Build/ios_build.sh`, `Build/verify_ios_environment.sh`, `Build/build_adscontrol.sh`, `Build/verify_binary.sh`, `Build/verify_package.sh`, `Build/build_manifest.json`, `Build/BUILD_INSTRUCTIONS.md` (all verified `bash -n` exit `0`).
