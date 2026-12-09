# Spam Throw Item — Deep Source & Binary Audit (`Làng Sói-5.40.1196.ipa`)

## 1. Tools Used & Availability

| Tool | Status | Version / Evidence |
|---|---|---|
| `Perfare/Il2CppDumper` | **Installed & Executed** | `v6.7.46` (`dump/tool_based_il2cpp/il2cppdumper.log`, ExitCode `0`) |
| Python Mach-O & Metadata v31 Forensic Scripts | **Executed** | `Tools/extract_il2cpp_mappings.py` & ARM64 binary/struct cross-checks |
| `llvm-objdump` / `llvm-readobj` / `otool` / `nm` / `Ghidra` / `IDA` | **Not Installed** | Verified via `shutil.which` (`None`) on Windows host |

## 2. IPA & Binary Identity

- **Original IPA:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`)
- **Main Executable (`Payload/LngSi.app/LngSi`):** `7,676,144` bytes, ARM64 (`0x100000c`), UUID `5475113E-D685-34EF-BFDB-6F8C34D00098`, `cryptid=0`
- **UnityFramework (`Payload/LngSi.app/Frameworks/UnityFramework.framework/UnityFramework`):** `162,295,888` bytes, SHA-256 `550d98de45619c72888a167a4ef3ccdfafb03eac79e9942372cb7adeff62e9b9`, UUID `C7D3AED6-EC35-31EC-B0A9-D8678A884E79`, `cryptid=0`
- **`global-metadata.dat`:** `23,747,868` bytes, SHA-256 `e6afa254b83ee61d5dfd264a26afb28f330fff58297cfa710563339b8e5759ee`, Version `31`, `CodeRegistration = 0x88E0218`, `MetadataRegistration = 0x8B89D48`

## 3. Complete Throw Item Call Graph

1. **Inventory & Ownership (`ThrowItemsModel`, `TypeDefIndex 5444`):**
   - `listThrowItems` (`0x20`, `List<ItemThrow>`), `listGiftItems` (`0x28`, `List<ItemThrow>`).
   - `GetThrowItemsList(Action, Action)` (`0x575F20C`, MethodDef `22534`, Token `0x06005807`).
   - `UseWeapon(string id_weapon, string instanceId, string targetId)` (`0x575FCAC`, MethodDef `22540`, Token `0x0600580d`).
2. **UI Selection (`ThrowItemsViewController`, `TypeDefIndex 5447` & `CellThrowItem`, `TypeDefIndex 5430`):**
   - `TapItem(ItemThrow, Action<ItemThrow>)` (`0x5762DE0`) selects `ItemThrow` into `InGameDataAdmin.itemThrow` (`0x118`).
3. **Throw Request (`RealTimeManagerPortal`, `TypeDefIndex 4023`):**
   - `SendThrowItem(int seatIdxFrom, int seatIdxTo, string itemId, int quantity = 1)` (`0x557EA50`, MethodDef `15908`, Token `0x06003e25`, 4 params).
   - Packet event name: `RealtimeServerPortal.EventName.THROW_ITEM = "ActionThrowStuff"` (`TypeDefIndex 1658`).
4. **Server Response & Visuals:**
   - `RealtimeServerPortal.OnResponseThrowStuff(PacketSentToPlayer)` (`0x5264784`) -> `RealTimeManagerPortal.ResponseThrowStuff(ThrowItemData)` (`0x557E104`, MethodDef `15893`, Token `0x06003e16`) -> `OnReceivedThrowItemPacket` (`0x30`, `ThrowItemEvent`) -> `GameMiscController.OnShowItemThrow(int, int, string, int)` (`0x55BB100`).

## 4. Root Cause of Previous Non-Functional Implementation & Fix

- **Root Cause:** `MiscThrowItemController.m` previously had zero `Il2CppRuntimeBridge` integration and unconditionally returned `Unavailable (No staging throw API)`.
- **Fix Implemented:**
  - Added `inspectOrExecuteThrowItemWithEnabled:targetSeatIndex:executeSingleAuthorizedThrow:` in `Source/Il2CppRuntimeBridge.m`.
  - Resolves `RealTimeManagerPortal.SendThrowItem` (`4` args), `InGameDataAdmin.itemThrow`, `ItemThrow` (`item_id`, `owned`, `quantity`), `playerControllerMine.SeatIndex`, and live `lsPlayerController[]` target seat validation.
  - Enforces `1.0s` client cooldown, item ownership (`owned > 0`), and all `11` diagnostic codes (`MODULE_DISABLED` through `UNKNOWN_FAILURE`).
