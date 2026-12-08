# IPA RUNTIME DATAFLOW — LANG SOI 5.40.1196
**IPA:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa`  
**UnityFramework:** `162,295,888` bytes, Mach-O ARM64 (`magic=0xfeedfacf`)  
**global-metadata.dat:** `23,747,868` bytes, IL2CPP v31 (`magic=0xfab11baf`, `28,646` TypeDefinitions)

---

## 1. Module A — Ads Lifecycle
- `PlayFabCustomDataKey` (`Type[711]`): `RemoveAds` (server-synced entitlement).
- `DataAdmin` (`Type[1161]`): `_playfabManager`, `IsAllowShowInterstitialAds`, `NeedToShowAdsAnnounce`.
- `HomeController` (`Type[2188]`): `ButtonRemoveAds`, `RemoveAdsClick`, `RemoveAdsClickAsync`.
- `EndMatchAdSetting` (`Type[1071]`) & `RemoveAdsPopup` (`Type[3705]`): `_packageIdRemoveAds`, `_packageIdRemoveAdsOffer`.
- `Helios.Ads.AdsManager` (`Type[7679]`): `_adsService`, `_dataAdmin`, `ShowBannerAds`, `ShowRewardedVideoAds`, `ShowInterstitialAds`, `TestInterstitialAds`, `IsAdsAvailable`.

## 2. Module B — Hidden Roles & Abilities
- `ServerGamePlay.Hubs.Game.Model.Transfer.PlayerPublic` (`Type[5946]`): `SeatIndex`, `PeerId`, `IsAlive`, `RolePublic`, `RoleOriginalPublic`, `GangPublic`.
- `ServerGamePlay.Hubs.Game.Model.Transfer.PlayerPrivate` (`Type[5944]`): `RoleNow`, `GangNow`, `AbilityDay`, `AbilityNight`, `AbilityNightSecond`, `AbilityTarget1/2`.
- Scoped teammate DTOs: `PlayerWerewolf` (`5952`), `PlayerVampire` (`5950`), `PlayerCupid` (`5936`), `PlayerReaper` (`5948`), `PlayerBomber` (`5933`), `PlayerLittleGirl` (`5941` — no `RoleNow`), `WerewolfLinkedRevealData` (`5961`).
- Client UI controllers: `PlayerController` (`2741`: `RevealRoleNow`, `RevealRoleOriginal`), `GameAbilityController` (`4131`: `CheckPlayerIsDead`), `HomeController` (`2188`: `GetGameRole`, `SetGameRole`), `GameRole.GangCode` (`5988`).

## 3. Modules C & D — Voice (Dead & Muted)
- `InGameDataAdmin` (`Type[4293]`): `lsSeatDead`, `lsSeatDeadInPhase`.
- `RealTimeManagerPortal` (`Type[4023]`): `UpdateHellChannelPatch` (server-driven dead channel switch).
- `BlockVoiceMuteController` (`Type[152]`): `_isManuallyMuted`, `_sfuMutes`, `ApplyMute`, `MuteOnSfuAsync`, `CurrentSfuMute`, `IsManuallyMutedInGameWorld`.
- `Wwv.Voice.IWwvVoice` (`22620`), `WwvVoiceConfig` (`22644`: `AuthToken`, `DefaultRoom`, `MutedUplink`), `WwvVoiceErrorReason` (`22645`: `MicDenied`, `CannotMuteSelf`, `NotInRoom`, `RateLimited`).

## 4. Modules E & F — `IdxTo` (`seatIdxTo`) & Throw Item
- `<>c__DisplayClass169_0` (`4145`), `<OnShowItemThrowAsync>d__171` (`4157`), `<SantaClausGiftAsync>d__169` (`4161`): field **`seatIdxTo`** (target `SeatIndex` `1..16`).
- `InGameDataAdmin` (`4293`): `itemThrow`; `ItemThrow` (`5434`): `item_id`, `quantity`, `owned`, `itemInstanceID`.
- `ThrowItemsModel` (`5444`): `listThrowItems`, `GetThrowItemsList`.
- `InGameEventManager` (`4325`): `OnPlayerWantToThrowItem`; `RealTimeManagerPortal` (`4023`): `SendThrowItem`, `ResponseThrowStuff`.
