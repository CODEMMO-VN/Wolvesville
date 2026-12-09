# TOOLKIT DEBUG SYSTEM — iPHONE DEVICE GUIDE

- **Artifact to Install:** `AdsControl-iOS-ARM64-Theos` (Run `48269696657`, Artifact ID `16266586694`, commit `9a040a468415e9295a5e4e3ed7d9c86467f5b5a5`)
- **Target App:** `Làng Sói` `5.40.1196` (`com.Heallios.WerewolvesVoiceOnline`)

## How to Diagnose Any Issue on iPhone

1. Open the `WOLVESVILLE TOOLKIT` floating launcher and select the **`TEST`** tab.
2. Scroll to the bottom card: **`DEBUG & DIAGNOSTICS`**.
3. Ensure **`DEBUG & DIAGNOSTICS`** switch is **ON** (enabled by default).
4. Inspect the live readouts:
   - **Runtime Bridge:** Should transition from `WAITING_FOR_IL2CPP` to `RUNTIME_READY` once `UnityFramework` initializes.
   - **Module Health box:** Shows `[state] [diagnosticCode]` for each of the 5 modules (`Runtime Bridge`, `Multi-Channel Chat`, `Show All Player Roles`, `Spam Throw Item`, `Ads Control`).
   - **Errors / Warnings / Last Failure:** Immediately identifies the exact failing stage (`CLASS_NOT_FOUND`, `METHOD_NOT_FOUND`, `WAITING_FOR_MATCH`, `INVALID_TARGET`, `NO_AUTHORIZED_DATA`, etc.).
5. Tap **`Export ZIP`** to generate `WolvesvilleToolkit_Debug_<sessionId>.zip` containing `session_summary.json`, `runtime_events.jsonl`, `module_health.json`, `mapping_status.json`, `error_summary.json`, `build_info.json`, and `README.txt`, and share/AirDrop it via the iOS Share Sheet.
6. If a crash occurs, `Documents/WolvesvilleToolkitDebug/latest_session.jsonl` also retains the last flushed events alongside the iOS `.ips` crash report.
