# REMAINING BLOCKERS
**Commit:** `5c0a772` | **Latest CI Run:** `48119869189` (`259,000` bytes)

---

1. **Physical iPhone Device Verification (`DEVICE TEST NOT PERFORMED`):**
   - **Impact:** Blocks `Device Verified` for all 10 modules (dylib load, Login screen stability, floating launcher, Dark/Light UI, `NSUserDefaults` persistence across restart).
   - **Action to Unblock:** Download `AdsControl-iOS-ARM64-Theos` from `https://github.com/CODEMMO-VN/Wolvesville/actions/runs/48119869189`, inject `AdsControl.dylib` via ESign into `Làng Sói-5.40.1196.ipa`, install on iPhone, and capture runtime logs + screenshots.

2. **Authorized Staging Environment & Test Credentials (`EXTERNAL_API_REQUIRED` / `STAGING_REQUIRED`):**
   - **Impact:** Blocks `In-Game Verified` for Ads Control, Hidden Roles (other players), Voice When Dead, Voice When Muted, and Throw Item (`SendThrowItem`).
   - **Action to Unblock:** Provision Wolvesville staging test accounts, `WolvesvilleAuthorizedTestFeedURL` (`https://...`), authorized Ads test entitlement, and staging SFU/Throw test access.
