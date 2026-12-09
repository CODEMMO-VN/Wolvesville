# Show All Player Roles — Runtime & Binary Evidence

- **Source Files:** `Source/PlayerCardRoleRenderer.h/.m`, `Source/ShowAllPlayerRolesController.h/.m`, `Source/HiddenRolesManager.m`, `Source/HiddenRolesSectionView.m`, `Source/Il2CppRuntimeBridge.m`.
- **TEST Tab UI (`VERIFIED_STATIC`):** Contains only `SHOW ALL PLAYER ROLES` ON/OFF switch + 1-line status label (`HiddenRolesSectionView.m`).
- **Binary Card Rendering (`VERIFIED_BINARY`):** `PlayerController.ShowRevealRoleUI()` (`TypeDefIndex 2741`, `0x06002a36`, RVA `0x53CCC68`) activates `_goMaskRoleRevealed` (`0xC8`) via `GameObject.SetActive(true)` (`0x6A80ED0`), resolves `playerData` (`0x30`) -> `roleCode` (`0x38`), calls `AssetsManager.GetIcon(string)` (`0x51ADD34`) on `_assetsManager` (`0x458`), and assigns `_imgRoleRevealed` (`0xD0`) via `Image.set_sprite(Sprite)` (`0x6B97AB8`).
- **Lifecycle & Restoration (`FIXED_AND_RETESTED`):** Multi-match `2.0s` timer preserved across match end (`restoreCardIndicatorsOnMatchEnd`), `AdsControlLifecycle.dealloc` stops timer, and `originallyRevealed` + `PlayerController.get_isDead()` (`0x53C5534`) preserves game-owned badges.
- **Physical Device & Before/After Screenshots (`BLOCKED`):** No physical iPhone available in workspace.
