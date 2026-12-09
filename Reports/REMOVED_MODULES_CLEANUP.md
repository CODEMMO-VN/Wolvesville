# Removed Modules Cleanup Report

## 1. Removed Features

1. **Voice Chat Khi Chết** (`MiscVoiceWhenDeadController`)
2. **Voice Chat Khi Bị Câm** (`MiscVoiceWhenMutedController`)
3. **IdxTo** (`MiscIdxToController`)

## 2. Files Deleted (`git rm`)

- `Source/MiscVoiceWhenDeadController.h`
- `Source/MiscVoiceWhenDeadController.m`
- `Source/MiscVoiceWhenMutedController.h`
- `Source/MiscVoiceWhenMutedController.m`
- `Source/MiscIdxToController.h`
- `Source/MiscIdxToController.m`

## 3. Updated Files & Removed Keys

- `Makefile`: Removed the 3 `.m` files from `AdsControl_FILES`.
- `Source/MiscSettings.h` / `.m`: Removed `voiceWhenDeadEnabled`, `voiceWhenMutedEnabled`, `idxToSeatIndex`, and `NSUserDefaults` keys `kMiscVoiceDeadKey`, `kMiscVoiceMutedKey`, `kMiscIdxToKey`. Replaced with `throwTargetSeatIndex` (`kMiscThrowTargetSeatKey`).
- `Source/MiscManager.h` / `.m`: Removed `voiceDeadController`, `voiceMutedController`, `idxToController` and their setters; retained only `throwItemController` and `settings`.
- `Source/MiscSectionView.m`: Removed Voice Dead switch, Voice Muted switch, and IdxTo slider; retained only `SPAM THROW ITEM` toggle, Target Seat slider (`1..16`), `Validate & Throw (1x)` button, and diagnostic status label.
- `Source/AdsControlPanel.m`: Adjusted `_testPage` layout so `MiscSectionView` sits cleanly below the toggle-only `HiddenRolesSectionView`.
- `Tests/test_adscontrol_logic.py`: Removed obsolete Voice/IdxTo tests and added dangling-reference checks verifying zero occurrences of removed symbols/keys across `Source/`.

## 4. Preserved Modules

- `Ads Control` (`AdsControlPanel`, `AdsEntitlementService`, `AdsStatusPresenter`, `AdsFloatingLauncher`)
- `Show All Player Roles` (`ShowAllPlayerRolesController`, `PlayerCardRoleRenderer`, `HiddenRolesManager`, `HiddenRolesSectionView`)
- `Spam Throw Item` (`MiscThrowItemController`, `MiscManager`, `MiscSectionView`)
- Shared IL2CPP & UI infrastructure (`Il2CppRuntimeBridge`, `AdsOverlayTheme`, `AdsControlLifecycle`)
