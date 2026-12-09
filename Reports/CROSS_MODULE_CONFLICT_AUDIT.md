# CROSS-MODULE CONFLICT AUDIT REPORT

| Resource | Ads Control | Multi-Channel Chat | Show All Roles | Spam Throw Item | Shared UI / Lifecycle | Conflict Verdict |
|---|---|---|---|---|---|---|
| **IL2CPP Bridge** | On-demand | 1.0s `dispatch_source` | 2.0s `NSTimer` (if ON) | On-demand | None | Serialized on main queue (`runOnMainThreadSync:`); `ensureIl2CppThreadAttached` shared |
| **Timers** | None | `syncTimer` (paused in BG) | `liveSyncTimer` (stopped OFF/dealloc) | None | 3 launch `dispatch_after` | Isolated; guarded against duplicate creation |
| **Observers** | None | None | None | None | 4 `NSNotificationCenter` observers | Single registration in `startIfTargetApplication`; removed in `dealloc` |
| **GCHandles** | None | `uintptr_t` 64-bit (`trackedChatRowHandles`) | None | None | None | Exclusive to Chat; freed on match end / pointer change / dealloc |
| **Match End Hook** | None | `clearSessionForReason:` | `restoreCardIndicatorsOnMatchEnd` | `stopActiveTestsForReason:` | Panel callbacks | Coordinated in `AdsControlPanel` via weak captures |

**Verdict:** `VERIFIED_SOURCE` / `VERIFIED_STATIC` — zero cross-module resource conflicts or duplicate registrations.
