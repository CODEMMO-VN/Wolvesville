# 09 — Chat & Channel System Analysis (`5.41.1874`)

**Verification Classification:** `STATIC VERIFIED` (from `Il2CppDumper v6.7.46` dump of `UnityFramework` v5.41.1874, UUID `775a8a81-2326-33e2-9fdf-1ee33d79b989`)

---

## 1. Core Chat & Channel Classes

| Class | `TypeDefIndex` | Role |
|---|---|---|
| `InGameChatLogController` | `4575` | Manages in-game chat log UI and reloads message list |
| `MessageLogViewData` | `1330` | Backing view-data container for chat messages |
| `MessageLogInGame` | `4560` | Individual in-game chat entry (inherits `MessageLogBase`) |
| `InGameChatMessageData` | `6528` | Network DTO received from server for chat messages |
| `RealTimeManagerPortal` | `4310` | Receives `ResponseChatMessage` and sends `SendChatMessage` / `SendSoulBroadcast` |
| `InGameDataAdmin` | `4588` | Stores channel ownership metadata (`deadChannelOwnerInDeck` at `0xD8`) |

---

## 2. Verified Field & Method Layout (`5.41.1874`)

### `InGameChatLogController` (`TypeDefIndex: 4575`)
| Member | Kind | Offset / RVA | Type |
|---|---|---|---|
| `_lsMessageViewData` | Field | `0x70` | `MessageLogViewData` |
| `Reload()` | Method | `0x5CA5AAC` | Refreshes displayed chat rows from view data |

### `MessageLogViewData` (`TypeDefIndex: 1330`)
| Field | Offset | Type |
|---|---|---|
| `_lsMessage` | `0x20` | `List<MessageLogInGame>` |

### `MessageLogInGame` (`TypeDefIndex: 4560`, inherits `MessageLogBase`)
| Field | Offset | Type / Meaning |
|---|---|---|
| `seatIdx` | `0x7C` | Sender seat index |
| `isDead` | `0x80` | Whether sender was dead |
| `isHideSeat` | `0x81` | Server-controlled anonymity flag (hides seat identity in UI when true) |
| `isSoulBroadcast` | `0x82` | Soul broadcast flag |
| `stage` | `0x84` | Match stage when message was sent |
| `chanel` | `0x88` | Channel enum (`Public=2`, `Werewolves=3`, `InJail=4`, `InBed=5`, `Hell=6`, etc.) |
| `typeChatLog` | `0x8C` | Chat log entry type |
| `timestamp` | `0x90` | Message timestamp |
| `blockRevealKey` | `0x98` | Reveal blocking key |

### `InGameChatMessageData` (`TypeDefIndex: 6528`)
| Field | Offset | Meaning |
|---|---|---|
| `message` | `0x10` | Message text |
| `seatIdx` | `0x18` | Sender seat index |
| `isDead` | `0x1C` | Sender dead state |
| `isHideSeat` | `0x20` | Anonymity flag |
| `stage` | `0x24` | Match stage |
| `chanel` | `0x28` | Channel ID |
| `timestamp` | `0x30` | Timestamp |
| `snitchingStatus` | `0x38` | Snitching indicator status |
| `afkWarningStatus` | `0x3C` | AFK warning status |
| `chatWarnReason` | `0x40` | Chat moderation warning reason |

---

## 3. Channel Access & Anonymity Boundaries

1. **Server-Filtered Delivery:**
   - `RealTimeManagerPortal.ResponseChatMessage(InGameChatMessageData)` -> `CreateMessageLog(InGameChatMessageData)` only receives packets for channels the **server** authorizes for the local player (`Public=2`, `Werewolves=3`, `InJail=4`, `InBed=5`, `Hell=6`, plus `deadChannelOwnerInDeck` at `InGameDataAdmin + 0xD8`).
   - Private channels belonging to roles the local player does not occupy or cannot access are **never** transmitted to the client.
2. **Outgoing Messages:**
   - `SendChatMessage(MessageLogInGame)` uses `ClientOpCode.ActionSendMessage = 13`.
   - `SendSoulBroadcast(string)` uses `ClientOpCode.ActionSoulBroadcast = 20`.
3. **Anonymous Identity (`isHideSeat`):**
   - `MessageLogInGame.isHideSeat` (`0x81`) and `InGameChatMessageData.isHideSeat` (`0x20`) control whether the client UI hides the sender's seat.
   - When the server sets `isHideSeat == true` and strips or masks `seatIdx` (e.g., `-1` or sentinel), the client cannot recover the hidden seat; only when `seatIdx` is legitimately populated in the received `MessageLogInGame` / `InGameChatMessageData` can the client inspect it.
4. **Toolkit State:**
   - Multi-Channel Chat (cross-channel unauthorized reading) was previously removed from the Toolkit because private channels are server-filtered.
   - `AnonymousIdentityDisplay` inspects `MessageLogInGame` / `InGameChatLogController._lsMessageViewData` (`0x70`) -> `_lsMessage` (`0x20`) only for messages actually delivered to the client.
