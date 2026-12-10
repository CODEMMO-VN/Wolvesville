# 08 — Item System Analysis (`5.41.1874`)

**Verification Classification:** `STATIC VERIFIED` (from `Il2CppDumper v6.7.46` dump of `UnityFramework` v5.41.1874, UUID `775a8a81-2326-33e2-9fdf-1ee33d79b989`, `global-metadata.dat` v31)

---

## 1. Core Item & Throw-Item Classes

| Class | `TypeDefIndex` | Role in Client |
|---|---|---|
| `ThrowItemsModel` | `5986` | Client-side inventory/cache model for throwable items and gifts |
| `ItemThrow` | `5976` | Individual item descriptor (`item_id`, name, quantity, ownership) |
| `ThrowItemData` | `6530` | Network payload representing a throw-item event (`seatIdxFrom`, `seatIdxTo`, `itemId`, `quantity`) |
| `InGameDataAdmin` | `4588` | Holds `itemThrow` reference at field offset `0x120` |
| `RealTimeManagerPortal` | `4310` | Sends and receives throw-item network messages |

---

## 2. Verified Field & Method Layout (`5.41.1874`)

### `ThrowItemsModel` (`TypeDefIndex: 5986`)
| Member | Kind | Offset / RVA | Type / Signature |
|---|---|---|---|
| `listThrowItems` | Field | `0x20` | `List<ItemThrow>` |
| `listGiftItems` | Field | `0x28` | `List<ItemThrow>` |
| `GetThrowItemsList` | Method | `0x5E74C84` | Returns available throw items list |
| `ChangeLocalCachedItemQuantity` | Method | `0x5E74F8C` | Mutates local cached item count |
| `SetLocalCachedItemQuantity` | Method | `0x5E752DC` | Sets absolute local cached item count |
| `UseWeapon` | Method | `0x5E75724` | Local item/weapon consumption helper |

### `ItemThrow` (`TypeDefIndex: 5976`)
| Field | Offset | Notes |
|---|---|---|
| `item_id` | `0x10` | String identifier of the throwable item |
| `tem_name` | `0x18` | Display name field (exact spelling in metadata: `tem_name`) |
| `quantity` | `0x20` | Local cached quantity |
| `isGift` | `0x30` | Boolean indicating gift item vs standard throwable |
| `owned` | `0x40` | Ownership flag |
| `itemInstanceID` | `0x48` | Instance identifier |

### `ThrowItemData` (`TypeDefIndex: 6530`)
| Field | Offset | Notes |
|---|---|---|
| `seatIdxFrom` | `0x10` | Sender seat index |
| `seatIdxTo` | `0x14` | Target seat index |
| `itemId` | `0x18` | Item identifier |
| `quantity` | `0x20` | Quantity thrown |

### `RealTimeManagerPortal` (`TypeDefIndex: 4310`)
- `SendThrowItem(int seatIdxFrom, int seatIdxTo, string itemId, int quantity = 1)` at RVA `0x5C33C28` (dispatches `ClientOpCode.ActionThrowStuff = 12`).
- `ResponseThrowStuff(ThrowItemData)` handles incoming/confirmed throw-item broadcasts from the server.

---

## 3. Data Flow & Server Authority

1. **Inventory Source:** `ThrowItemsModel.listThrowItems` (`0x20`) holds the client's cached `List<ItemThrow>` with `item_id`, `quantity`, and `owned`.
2. **Action Dispatch:** Calling `SendThrowItem(seatIdxFrom, seatIdxTo, itemId, quantity)` (`0x5C33C28`) emits `ClientOpCode.ActionThrowStuff` (`12`) over the realtime connection.
3. **Local Cache vs Server Truth:** `ChangeLocalCachedItemQuantity` (`0x5E74F8C`) and `SetLocalCachedItemQuantity` (`0x5E752DC`) update only the **local cache**. Actual item ownership, quantity deduction, and broadcast to other players (`ResponseThrowStuff`) remain **server-validated**.
4. **Toolkit Integration Status:** `Il2CppRuntimeBridge.m` resolves `fetchAvailableThrowItems` and `inspectOrExecuteThrowItemWithEnabled:` dynamically by class/method/field name via IL2CPP runtime reflection (`ensureResolved`), avoiding hardcoded RVAs across updates.

---

## 4. Edge Cases & Feasibility Boundaries

- **Client-Authorized Automation:** Automating `SendThrowItem` for items genuinely owned (`owned == true`, `quantity > 0`) against valid target seats during an active match is **FEASIBLE (Client-Authorized)**.
- **Inventory Spoofing:** Modifying `ItemThrow.quantity` (`0x20`) or `owned` (`0x40`) in memory only alters local UI/cache; server rejects `ActionThrowStuff` (`12`) when backend inventory is zero.
- **Lifecycle Safety:** `InGameDataAdmin.itemThrow` (`0x120`) and `ThrowItemsModel` references are match/session-scoped and must be null-checked on match exit, disconnect, or scene reload.
