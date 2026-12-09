# FINAL IL2CPP MAPPING MATRIX — `Làng Sói 5.40.1196`

- **Binary:** `Payload/LngSi.app/Frameworks/UnityFramework.framework/UnityFramework` (`0xFEEDFACF` ARM64, `LC_UUID: C7D3AED6-EC35-31EC-B0A9-D8678A884E79`)
- **Metadata:** `global-metadata.dat` v31 (`dump/tool_based_il2cpp/dump.cs`, `dump/tool_based_il2cpp/script.json`)

---

## 1. Methods Used by `Il2CppRuntimeBridge.m`

| Class | Method | Signature | RVA | ARM64 Prologue (16B LE) | Status |
|---|---|---|---|---|---|
| `UnityEngine.Object` | `FindObjectsOfType(Type, bool)` | `UnityEngine_Object_array* (System_Type_o*, bool, const MethodInfo*)` | `0x6A8A8BC` | `A9BD57F6 A9014FF4 A9027BFD 910083FD` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `UnityEngine.Object` | `op_Implicit(Object)` | `bool (UnityEngine_Object_o*, const MethodInfo*)` | `0x6A88AD0` | `A9BD57F6 A9014FF4 A9027BFD 910083FD` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `UnityEngine.GameObject` | `SetActive(bool)` | `void (UnityEngine_GameObject_o*, bool, const MethodInfo*)` | `0x6A80ED0` | `A9BD57F6 A9014FF4 A9027BFD 910083FD` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `UnityEngine.GameObject` | `get_activeSelf()` | `bool (UnityEngine_GameObject_o*, const MethodInfo*)` | `0x6A80FE8` | `A9BE4FF4 A9017BFD 910043FD 900156B3` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `UnityEngine.UI.Image` | `get_sprite()` | `UnityEngine_Sprite_o* (UnityEngine_UI_Image_o*, const MethodInfo*)` | `0x6BA71D4` | `F9406C00 D65F03C0 A9BE4FF4 A9017BFD` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `UnityEngine.UI.Image` | `set_sprite(Sprite)` | `void (UnityEngine_UI_Image_o*, UnityEngine_Sprite_o*, const MethodInfo*)` | `0x6B97AB8` | `6DBB23E9 A9015FF8 A90257F6 A9034FF4` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `DataAdmin` | `IsAllowShowInterstitialAds()` | `bool (DataAdmin_o*, const MethodInfo*)` | `0x59D78E0` | `A9BE4FF4 A9017BFD 910043FD F9403808` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `Helios.Ads.AdLoadLifecycle` | `get_IsInitialized()` | `bool (Helios_Ads_AdLoadLifecycle_o*, const MethodInfo*)` | `0x59B6310` | `D10143FF A9034FF4 A9047BFD 910103FD` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `Helios.Ads.AdsManager` | `IsAdsAvailable(int32_t)` | `bool (Helios_Ads_AdsManager_o*, int32_t, const MethodInfo*)` | `0x59BA8D4` | `A9BD57F6 A9014FF4 A9027BFD 910083FD` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `PlayerController` | `get_isDead()` | `bool (PlayerController_o*, const MethodInfo*)` | `0x53C5534` | `394E1400 D65F03C0 A9BE4FF4 A9017BFD` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `PlayerController` | `ShowRevealRoleUI()` | `void (PlayerController_o*, const MethodInfo*)` | `0x53CCC68` | `D10143FF A90257F6 A9034FF4 A9047BFD` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `RealTimeManagerPortal` | `SendThrowItem(int32_t, int32_t, String, int32_t)` | `void (RealTimeManagerPortal_o*, int32_t, int32_t, System_String_o*, int32_t, const MethodInfo*)` | `0x557EA50` | `A9BB67FA A9015FF8 A90257F6 A9034FF4` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `InGameChatLogController` | `Reload()` | `void (InGameChatLogController_o*, const MethodInfo*)` | `0x55EC0E0` | `A9BE4FF4 A9017BFD 910043FD AA0003F3` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |

---

## 2. Fields Used by `Il2CppRuntimeBridge.m` (Resolved Dynamically by Name)

| Class (`TypeDefIndex`) | Field | Type | Offset | Status |
|---|---|---|---|---|
| `RealTimeManagerPortal` | `_inGameDataAdmin` | `InGameDataAdmin` | `0x190` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `InGameDataAdmin` (`4293`) | `matchingData` / `playerControllerMine` / `lsPlayerController` | `MatchingData` / `PlayerController` / `PlayerController[]` | `0x20` / `0x50` / `0x58` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `InGameDataAdmin` (`4293`) | `gameStage` / `channelVoiceJoined` / `channelChatJoined` / `itemThrow` / `isQuitting` | `Stage` / `VoiceChannel.Type` / `VoiceChannel.Type` / `ItemThrow` / `bool` | `0x78` / `0x104` / `0x108` / `0x118` / `0x159` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `MatchingData` | `matchId` | `string` | `0x18` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `DataAdmin` | `currentMatchId` | `string` | `0x50` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `PlayerController` (`2741`) | `playerData` / `isMine` / `_goMaskRoleRevealed` / `_imgRoleRevealed` / `SeatIndex` / `_assetsManager` | `PlayerData` / `bool` / `GameObject` / `Image` / `int` / `AssetsManager` | `0x30` / `0x50` / `0xC8` / `0xD0` / `0x120` / `0x458` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `PlayerData` (`2742`) | `id` / `displayName` / `roleCode` / `isSilencerMuted` | `string` / `string` / `RoleCode` / `bool` | `0x20` / `0x28` / `0x38` / `0x54` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `ItemThrow` (`5434`) | `item_id` / `tem_name` / `quantity` / `owned` | `string` / `string` / `int` / `int` | `0x10` / `0x18` / `0x20` / `0x40` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `InGameChatLogController` | `_enhancedScroller` / `_lsMessageViewData` / `_rectChatCanvas` / `_txtCheckTextSize` | `EnhancedScroller` / `List<MessageLogViewData>` / `RectTransform` / `TextMeshProUGUI` | `0x30` / `0x70` / `0x128` / `0x148` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `MessageLogViewData` (`1280`) | `_lsMessage` | `List<MessageLogInGame>` | `0x20` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `MessageLogBase` (`1282`) | `id` / `playerId` / `message` / `content` / `displayName` / `displayNameToShow` | `string` | `0x20` / `0x28` / `0x30` / `0x38` / `0x40` / `0x48` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `MessageLogInGame` (`4265`) | `seatIdx` / `chanel` / `typeChatLog` / `timestamp` | `int` / `VoiceChannel.Type` / `InGameLogChatType` / `long` | `0x7C` / `0x88` / `0x8C` / `0x90` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
| `Helios.Ads.AdsManager` | `_adsService` | `IAdsService` | `0x28` | `VERIFIED_BINARY` / `VERIFIED_SOURCE_USAGE` |
