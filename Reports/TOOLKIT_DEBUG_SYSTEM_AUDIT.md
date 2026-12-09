# TOOLKIT DEBUG SYSTEM AUDIT — WOLVESVILLE TOOLKIT

- **Code Commit:** `9a040a468415e9295a5e4e3ed7d9c86467f5b5a5`
- **CI Run / Artifact:** `48269696657` (`completed` / `success`) | `AdsControl-iOS-ARM64-Theos` (`16266586694`, `361207` bytes)
- **Target IPA:** `Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `UnityFramework` `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`)
- **Static Audit:** `STATIC_AUDIT files=74 checks=334 errors=0`
- **Unit & Integration Tests:** `Ran 59 tests in 0.035s — OK`

---

## 1. Architecture Summary

| Component | File | Responsibility |
|---|---|---|
| Event Model | `Source/ToolkitDiagnosticEvent.h/.m` | Structured event (`timestamp`, `sessionId`, `moduleName`, `componentName`, `methodName`, `eventCategory`, `diagnosticCode`, `severity`, `runtimeState`, `matchState`, `executionResult`, `errorDetails`), sanitized JSONL & short line formatting |
| Ring Buffer Logger | `Source/ToolkitDebugLogger.h/.m` | Serial queue (`com.heallios.toolkit.debuglogger`), 250-event ring buffer, `256 KB` disk rotation (`latest_session.jsonl`), error/warning counters, error code histogram, crash-context snapshot |
| Coordinator | `Source/ToolkitDebugManager.h/.m` | Singleton `+sharedManager`, `debugEnabled` (`NSUserDefaults`), 5-module health map, `recordRuntimeBridgeStage:`, background flush & clear |
| ZIP Exporter | `Source/ToolkitDebugExporter.h/.m` | Pure C CRC32 + ZIP Store archive containing 7 files (`session_summary.json`, `runtime_events.jsonl`, `module_health.json`, `mapping_status.json`, `error_summary.json`, `build_info.json`, `README.txt`) |
| Debug UI Section | `Source/ToolkitDebugSectionView.h/.m` | Embedded in `TEST` tab (`AdsControlPanel.m` `_testPage` `y=484.0, h=250.0`), showing Debug Mode switch, Runtime Bridge Status, Error/Warning counters, Last Failure, 5-module health, Recent Events, `Export ZIP`, `Clear Debug` |

---

## 2. Performance, Memory & Crash Safety

- **No per-frame logging / no polling:** Events are only emitted on state transitions, explicit actions, or failures (e.g., `MultiChannelChatManager.syncNow` and `Il2CppRuntimeBridge.ensureResolved` only log when state changes or an error occurs).
- **No main-thread blocking disk I/O:** Disk flushes run asynchronously on `logQueue` (`QOS` background/serial), and ZIP export encodes on `QOS_CLASS_USER_INITIATED` before presenting `UIActivityViewController` on main thread.
- **No IL2CPP object / GCHandle retention:** `ToolkitDiagnosticEvent` stores only sanitized `NSString` metadata and never retains `Il2CppObject*` pointers or GCHandles.
- **Privacy & Security:** No chat message contents, credentials, tokens, memory pointers, or secret production player roles are logged or exported.
- **Device Status:** `DEVICE_VERIFICATION_BLOCKED` (not yet executed on physical iPhone).
