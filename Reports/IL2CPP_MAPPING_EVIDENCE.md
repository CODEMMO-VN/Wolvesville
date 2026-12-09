# IL2CPP Mapping Evidence (`Show All Player Roles`)

## 1. Verified Method Table

| Namespace | Class (`TypeDefIndex`) | Method & Signature | MethodDef | Token | Native RVA | ARM64 Bytes (`UnityFramework`) | Status |
|---|---|---|---:|---|---|---|---|
| `""` | `PlayerController` (`2741`) | `void ShowRevealRoleUI()` | `10805` | `0x06002a36` | `0x53CCC68` | `ff4301d1f65702a9f44f03a9` | **VERIFIED_BINARY** |
| `""` | `PlayerController` (`2741`) | `bool get_isDead()` | `10723` | `0x060029e4` | `0x53C5534` | `00144e39c0035fd6f44fbea9` | **VERIFIED_BINARY** |
| `""` | `AssetsManager` (`97`) | `Sprite GetIcon(string id)` | `90` | `0x0600005b` | `0x51ADD34` | `ff0301d1f65701a9f44f02a9` | **VERIFIED_BINARY** |
| `UnityEngine` | `GameObject` (`19051`) | `void SetActive(bool value)` | `119174` | `0x06000ec7` | `0x6A80ED0` | `f657bda9f44f01a9fd7b02a9` | **VERIFIED_BINARY** |
| `UnityEngine` | `GameObject` (`19051`) | `bool get_activeSelf()` | `119175` | `0x06000ec8` | `0x6A80FE8` | `f44fbea9fd7b01a9fd430091` | **VERIFIED_BINARY** |
| `UnityEngine.UI` | `Image` (`23760`) | `Sprite get_sprite()` | `162439` | `0x06000141` | `0x6BA71D4` | `006c40f9c0035fd6f44fbea9` | **VERIFIED_BINARY** |
| `UnityEngine.UI` | `Image` (`23760`) | `void set_sprite(Sprite value)` | `162440` | `0x06000142` | `0x6B97AB8` | `e923bb6df85f01a9f65702a9` | **VERIFIED_BINARY** |

## 2. Verified Field Table

| Declaring Class (`TypeDefIndex`) | Field | Type | Field Index | Token | Offset | Kind | Status |
|---|---|---|---:|---|---|---|---|
| `PlayerController` (`2741`) | `playerData` | `PlayerData` | `14039` | `0x040036d8` | `0x30` | Instance | **VERIFIED_BINARY** |
| `PlayerController` (`2741`) | `_goMaskRoleRevealed` | `UnityEngine.GameObject` | `14061` | `0x040036ee` | `0xC8` | Instance | **VERIFIED_BINARY** |
| `PlayerController` (`2741`) | `_imgRoleRevealed` | `UnityEngine.UI.Image` | `14062` | `0x040036ef` | `0xD0` | Instance | **VERIFIED_BINARY** |
| `PlayerController` (`2741`) | `_assetsManager` | `AssetsManager` | `14183` | `0x04003768` | `0x458` | Instance | **VERIFIED_BINARY** |
| `PlayerData` (`2742`) | `roleCode` | `GameRole.RoleCode` (`int32`) | `14386` | `0x04003833` | `0x38` | Instance | **VERIFIED_BINARY** |
