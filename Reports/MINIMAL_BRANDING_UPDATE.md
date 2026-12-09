# MINIMAL BRANDING UPDATE REPORT

**File Modified:** `Source/AdsControlPanel.m`  
**Scope:** Strictly limited to 2 minimal UI branding changes (no class/file renames, no layout/theme/font-system/logic changes).

## 1. Two Changes Applied

1. **Header Title (`Source/AdsControlPanel.m` line 125):**
   - Changed `_titleLabel.text` from `@"ADS CONTROL"` to `@"WOLVESVILLE TOOLKIT"`.
   - Kept original frame (`CGRectMake(44.0, 11.0, width - 114.0, 20.0)`), font (`13.0pt Bold`), icon, and header buttons (`_`, `X`).
2. **Main/Dashboard Copyright Footer (`Source/AdsControlPanel.m` lines 177–182):**
   - Added a single centered `UILabel` (`@"© Bùi Văn Cương"`) at the bottom of `_dashboardPage` (`CGRectMake(pad, 220.0, cardW, 16.0)`, `10.0pt Regular`, `NSTextAlignmentCenter`, styled via `self.secondaryLabels` `[AdsOverlayTheme textSecondaryColor]`).
   - Appears only on the `Dash` tab; does not appear on `Set`, `Ads`, `Logs`, or `TEST`.
   - No extra cards, frames, icons, emojis, or panel size changes (`_dashboardPage` height `240.0`, `contentH = 244.0` unchanged).

## 2. Verification Results

- **`git diff`:** Confirmed strictly 2 changes in `Source/AdsControlPanel.m` (`+9/-1` lines).
- **Static Audit (`python Tests/static_audit.py`):** `STATIC_AUDIT files=64 checks=285 errors=0`.
- **Unit & Regression Tests (`python Tests/test_adscontrol_logic.py`):** `Ran 49 tests in 0.028s — OK`.
