# Player Card Rendering Verification (`ShowRevealRoleUI`)

## 1. ARM64 Instruction Trace of `PlayerController.ShowRevealRoleUI` (`0x53CCC68`)

Inspecting `UnityFramework` at RVA `0x53CCC68` (`ff4301d1f65702a9f44f03a9`) confirms exact behavior:
1. `+0x05c`: `LDR [this, #0xC8]` (`_goMaskRoleRevealed`) -> `+0x06c`: `BL 0x6A80ED0` (`UnityEngine.GameObject.SetActive(true)`).
2. `+0x070`: `LDR [this, #0x30]` (`playerData`) -> `+0x094`: `LDR [playerData, #0x38]` (`roleCode`).
3. `+0x0a4`: `BL 0x5D9CCDC` (`System.Enum.ToString`) -> `+0x0b0`: `BL 0x5B8E708` (`System.String.ToUpper`).
4. `+0x084`: `LDR [this, #0x458]` (`_assetsManager`) -> `+0x0c4`: `BL 0x51ADD34` (`AssetsManager.GetIcon(string)`).
5. `+0x080`: `LDR [this, #0xD0]` (`_imgRoleRevealed`) -> `+0x0d8`: `BL 0x6B97AB8` (`UnityEngine.UI.Image.set_sprite(Sprite)`).
6. `+0x0f4`/`+0x11c`: `BL 0x3D890B0` (`SingletonMono<InGameDataAdmin>.get_Instance`) -> `+0x158`: `BL 0x37A205C` (`List<int>.get_Item`).

**Side-Effect Verdict (**VERIFIED_BINARY**):** `ShowRevealRoleUI()` performs **only** local UI icon resolution and `_goMaskRoleRevealed` activation. It sends zero network packets, plays zero audio, and opens zero popups.

## 2. Restoration & Original-Indicator Preservation

- **Originally Revealed Cards (`originallyRevealed == YES`):** If `_goMaskRoleRevealed.get_activeSelf()` is already `YES` (e.g., slots 9 & 10), `Il2CppRuntimeBridge` records `originallyRevealed = YES` and never modifies or hides the card.
- **Dead Player Guard (**FIXED**):** `restoreTrackedCardEntry:` checks `PlayerController.get_isDead()` (`0x53C5534`) before hiding `_goMaskRoleRevealed`, preventing stale restoration from hiding a dead player's official game reveal.
- **UI Architecture (**VERIFIED_STATIC**):** `HiddenRolesSectionView.m` contains only the `SHOW ALL PLAYER ROLES` ON/OFF toggle card and 1-line status label (zero `UITableView`, zero `Unknown` table).
