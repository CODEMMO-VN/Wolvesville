# 11 — Runtime Evidence & Verification Classification (`5.41.1874`)

**Purpose:** Strictly separate what is `STATIC VERIFIED`, `UNIT TEST VERIFIED`, `BUILD VERIFIED`, `RUNTIME VERIFIED`, `DEVICE VERIFIED`, and `UNVERIFIED` for Wolvesville `5.41.1874`.

---

## 1. Classification Rules

- `STATIC VERIFIED`: Directly observed in the decrypted `5.41.1874` IPA (`UnityFramework` ARM64, `global-metadata.dat` v31), `Il2CppDumper v6.7.46` output, or `Source/` files read in this session.
- `UNIT TEST VERIFIED`: Executed in local Python test suites (`Tests/static_audit.py`, `Tests/test_adscontrol_logic.py`, `Tests/test_deep_gameplay_audit.py`) with exact observed output.
- `BUILD VERIFIED`: Verified via GitHub Actions ARM64 Theos build (`Run #109`, `48562286981`, `Success`, `320 KB`, commit `c9ae51e`).
- `RUNTIME VERIFIED` / `DEVICE VERIFIED`: **NONE claimed** unless directly observed from physical iPhone logs/screenshots captured on `5.41.1874` with the current build.
- `UNVERIFIED`: Runtime-only behavior, server-side responses, or physical device behavior not yet executed on `5.41.1874`.

---

## 2. Evidence Matrix

| Artifact / Claim | Classification | Evidence Source |
|---|---|---|
| `UnityFramework` (`172,203,440` bytes, ARM64, `cryptid=0`, UUID `775a8a81-2326-33e2-9fdf-1ee33d79b989`) | `STATIC VERIFIED` | Direct IPA extraction & Mach-O inspection (`SHA-256: 770825995bf12dd69b291ca6aabcf162702c6ca7b907a6996896c269e516ce0f`) |
| `global-metadata.dat` (`24,380,380` bytes, magic `0xFAB11BAF`, version `31`) | `STATIC VERIFIED` | Direct IPA extraction (`SHA-256: 3acc0dd09845b05b29f6a24a1f6fe264e863534fe59e4fe459c8cdf23d68eba3`) |
| `Il2CppDumper v6.7.46` (`25,318` types, `CodeRegistration=0x9172280`, `MetadataRegistration=0x946efc0`) | `STATIC VERIFIED` | `scratch/dump_541/` output |
| `InGameDataAdmin.lsPlayerController` (`0x58`) is `PlayerController[]` (C# array, not `List<>`) | `STATIC VERIFIED` | `Il2CppDumper` `dump.cs` for `TypeDefIndex: 4588` |
| `5.41.1874` Nameless/Sworn Ally/Necromancer/Borrowed Life fields & methods | `STATIC VERIFIED` | `Il2CppDumper` `dump.cs` (`gangPublic`, `namelessGangSworn`, `necromancerReviveRemain`, `deadChannelOwnerInDeck`, `_borrowedLifeEndsAtNight`, `OnAllyResponse`, `_allySignature`) |
| `UtilityUI.ShowLoadingWaiting(bool, string)` (`0x5F24760`, 2 parameters) | `STATIC VERIFIED` | `Il2CppDumper` `dump.cs` |
| Production `Source/` (`52` files, `26` `.m/.mm` in `Makefile`, `c9ae51e`) | `STATIC VERIFIED` + `BUILD VERIFIED` | `Source/` inspection + GitHub Actions Run `#109` (`48562286981`) |
| Simulated edge-case state machines (12 test groups) | `UNIT TEST VERIFIED` | `Tests/test_deep_gameplay_audit.py` + `Tests/test_adscontrol_logic.py` + `Tests/static_audit.py` |
| Live server-side Flee/Rank penalty outcome for `F-002` (`OUT TO HOME`) | `UNVERIFIED` | Requires live server/staging telemetry on `5.41.1874` |
| Live in-match behavior of all hooks on physical iPhone running `5.41.1874` | `UNVERIFIED` | No physical device runtime trace from `c9ae51e` on `5.41.1874` in this session |

---

## 3. Honesty Guarantee

No runtime or device-level claim is fabricated in this audit. All live-match behaviors that depend on server packets or Unity runtime execution on iOS hardware remain `UNVERIFIED` until tested on a physical iPhone running `5.41.1874`.
