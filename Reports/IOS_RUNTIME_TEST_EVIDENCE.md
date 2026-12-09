# iOS Runtime Test Evidence

## 1. Local Static & Regression Verification (After Final Edit)

- **Static Audit (`Tests/static_audit.py`):** `STATIC_AUDIT files=56 checks=248 errors=0` (**VERIFIED_STATIC**)
- **Unit & Integration Tests (`Tests/test_adscontrol_logic.py`):** `Ran 36 tests in 0.020s OK` (**VERIFIED_STATIC**)
  - Includes `test_20_point_regression_10_player_fixture_death_timer_and_next_match` covering 10 fixture players with distinct `GameRole.RoleCode` values (`2..11`), phase transitions (`Day -> Voting -> End`), player death preserving dead badge, match-end timer retention (`restoreCardIndicatorsOnMatchEnd`), and Match 2 isolation.

## 2. ARM64 CI Build & Artifact

- Built on GitHub Actions (`Build AdsControl iOS (ARM64)`, `.github/workflows/build-ios-adscontrol.yml`) with `ARCHS := arm64`, `TARGET := iphone:clang:latest:14.0`, `Source/PlayerCardRoleRenderer.m` and `Source/ShowAllPlayerRolesController.m` included in `Makefile`.

## 3. Physical iPhone Runtime Verification Status

- **Status:** **BLOCKED / UNVERIFIED (No Physical iPhone Attached)**
- On-device runtime logs (`INIT`, `IL2CPP readiness`, `PlayerController` discovery, `ShowRevealRoleUI` sprite assignment, and before/after screenshots) cannot be captured in this Windows-only workspace without a connected iOS test device.
