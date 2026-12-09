# COMPLETE FIELD OFFSET VERIFICATION MATRIX

Verified against `dump/il2cpp_fields.csv`, `dump/tool_based_il2cpp/dump.cs`, and `UnityFramework` ARM64 (`5.40.1196`).

| Declaring Type | Field | Token | Offset | Type / Kind | Source Usage | Status |
|---|---|---|---|---|---|---|
| `InGameDataAdmin` | `channelChatJoined` | `0x0400563e` | `0x108` | `VoiceChannel.Type` (`int32`) | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `InGameDataAdmin` | `gameStage` | `0x04005622` | `0x78` | `TimeSystem.Stage` (`int32`) | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `InGameDataAdmin` | `isQuitting` | `0x0400564d` | `0x159` | `bool` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `InGameDataAdmin` | `lsPlayerController` | `0x0400561c` | `0x58` | `PlayerController[]` (`Il2CppArray*`) | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `InGameDataAdmin` | `playerControllerMine` | `0x0400561b` | `0x50` | `PlayerController` ref | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `InGameDataAdmin` | `itemThrow` | `0x04005640` | `0x118` | `ItemThrow` ref | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `InGameChatLogController` | `_lsMessageViewData` | `0x0400555f` | `0x70` | `List<MessageLogViewData>` ref | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `InGameChatLogController` | `_enhancedScroller` | `0x04005557` | `0x30` | `EnhancedScroller` ref | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `InGameChatLogController` | `_rectChatCanvas` | `0x04005576` | `0x128` | `RectTransform` ref | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `InGameChatLogController` | `_txtCheckTextSize` | `0x0400557a` | `0x148` | `TextMeshProUGUI` ref | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `InGameChatLogController` | `_ingameDataAdmin` | `0x04005584` | `0x188` | `InGameDataAdmin` ref | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `MessageLogViewData` | `_lsMessage` | `0x040019d6` | `0x20` | `List<MessageLogInGame>` ref | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `MessageLogInGame` | `chanel`, `timestamp`, `seatIdx`, `typeChatLog` | `0x0400554b–52` | `0x7C–0x90` | Value types (`int32`, `int64`) | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `MessageLogBase` | `id`, `playerId`, `message` | `0x040019e7–e9` | `0x20–0x30` | `System.String` refs | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `ItemThrow` | `item_id`, `tem_name`, `quantity`, `owned` | `0x04006d6b–72` | `0x10`, `0x18`, `0x20`, `0x40` | `string` / `int32` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `PlayerController` | `_goMaskRoleRevealed`, `_imgRoleRevealed`, `_assetsManager`, `playerData`, `SeatIndex`, `isMine` | `0x040036d8–3768` | `0xC8`, `0xD0`, `0x458`, `0x30`, `0x120`, `0x50` | Unity refs / value types | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
| `PlayerData` | `id`, `displayName`, `roleCode`, `isSilencerMuted` | `0x04003830–3c` | `0x20`, `0x28`, `0x38`, `0x54` | `string` / `int32` / `bool` | `Il2CppRuntimeBridge.m` | `VERIFIED_BINARY` |
