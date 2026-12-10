# 10 — Network Data Flow Analysis (`5.41.1874`)

**Verification Classification:** `STATIC VERIFIED` (from `Il2CppDumper v6.7.46` dump of `UnityFramework` v5.41.1874, UUID `775a8a81-2326-33e2-9fdf-1ee33d79b989`)

---

## 1. Realtime Protocol Transport (`RealTimeManagerPortal`)

`RealTimeManagerPortal` (`TypeDefIndex: 4310`) is the central client-server realtime bridge in `5.41.1874`:
- Holds `_inGameDataAdmin` at offset `0x1A0`.
- Holds `_allySignature` (new in `5.41.1874` for Nameless/Sworn Ally mechanics).
- Tracks connection state via `InGameDataAdmin._realtimeConnectionState` (`0x180`).

---

## 2. Verified `ClientOpCode` Enum (`TypeDefIndex: 6525`)

| OpCode Name | Value | Direction / Purpose |
|---|---|---|
| `InfoPing` | `1` | Keepalive / latency ping |
| `InfoReady` | `2` | Client match-ready signal |
| `ActionVillagerVote` | `3` | Day lynch vote (`SendVillagerVoteRequest`) |
| `ActionWerewolfVote` | `4` | Night werewolf kill vote (`SendWerewolfVoteRequest`) |
| `ActionJoinVoiceMic` | `5` | Join realtime voice mic |
| `ActionLeaveVoiceMic` | `6` | Leave realtime voice mic |
| `ActionCastAbility` | `7` | Cast role ability |
| `ActionTestRole` | `8` | Role test / debug opcode (server-gated) |
| `ActionSelfSuicidal` | `9` | Self-suicidal action (`SendSuicidalRequest`) |
| `ActionReportSuicidal` | `10` | Report suicidal action |
| `ActionShowEmoji` | `11` | Show emoji |
| `ActionThrowStuff` | `12` | Throw item (`SendThrowItem` at `0x5C33C28`) |
| `ActionSendMessage` | `13` | Send chat message (`SendChatMessage`) |
| `FetchPacketSentToMe` | `16` | Packet fetch / sync |
| `ServerSendMessage` | `17` | Server message dispatch |
| `ActionBlasterBombHolderPassBomb` | `18` | Pass blaster bomb (`SendPassBlasterBombRequest`) |
| `ActionUserActivityPing` | `19` | User activity heartbeat |
| `ActionSoulBroadcast` | `20` | Soul broadcast (`SendSoulBroadcast`) |
| `EosRoomsRequest` | `21` | Epic Online Services voice room request |
| `ActionLixiSend` | `22` | Send Lixi event packet |
| `ActionLixiTap` | `23` | Tap Lixi event packet |

---

## 3. Verified Server-to-Client & Lifecycle Handlers

| Handler / Method on `RealTimeManagerPortal` | Purpose / Data Received |
|---|---|
| `OnAnnounceRoleMine` (field/handler at `0x60`) | Receives local player's own assigned role (and authorized allies) |
| `OnHeroJoining` | Hero joining event |
| `OnMatchReward` | End-of-match rewards |
| `OnAllyResponse` | `5.41.1874` Sworn Ally / Nameless gang response |
| `ResponseChatMessage(InGameChatMessageData)` | Authorized chat messages (`CreateMessageLog`) |
| `ResponseThrowStuff(ThrowItemData)` | Confirmed throw-item broadcast |
| `SendQuitGameMessage` (`0x5C33A10`) | Explicit client-initiated quit packet |
| `WaitGameConnectionCleanUpAndBackToHome` (`0x5C35ACC`) | Connection teardown and transition to Home scene |

---

## 4. Security & Trust Boundary Conclusions

1. **Zero Hidden-Role Leakage:** Server only sends `OnAnnounceRoleMine` for the local player and explicitly authorized team/ally roles (`OnAllyResponse`, pack/lover/revealed roles). Opponent `PlayerData.roleCode` remains unpopulated until server reveal.
2. **Disconnect / Flee Boundary (`F-002`):** Skipping `SendQuitGameMessage` (`0x5C33A10`) and calling `WaitGameConnectionCleanUpAndBackToHome` (`0x5C35ACC`) prevents the explicit client quit packet, **but** backend session timeout / disconnect detection remains server-authoritative.
3. **Dynamic Resolution Safety:** All Toolkit hooks and lookups in `Il2CppRuntimeBridge.m` resolve methods/fields by metadata name via IL2CPP C API (`il2cpp_class_from_name`, `il2cpp_class_get_method_from_name`, `il2cpp_class_get_field_from_name`) rather than hardcoded RVAs, preserving compatibility across the `5.40.1196` -> `5.41.1874` update (except where method arity changed, e.g. `UtilityUI.ShowLoadingWaiting(bool, string)` at `0x5F24760`).
