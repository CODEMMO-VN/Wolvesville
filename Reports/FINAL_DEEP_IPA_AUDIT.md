# FINAL DEEP IPA AUDIT — LANG SOI 5.40.1196
**IPA:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa`  
**Status:** `PASS` (IPA structure, Mach-O ARM64, IL2CPP v31 metadata verified)

---

## 1. IPA Structure & Main Executable (`Payload/LngSi.app`)
- **Bundle ID (`Info.plist`):** `com.Heallios.WerewolvesVoiceOnline`
- **Version / Build:** `5.40.1196` / `54001196`, `MinimumOSVersion`: `10.0`, `DTPlatformVersion`: `26.4`, `UISupportedDevices`: `None`
- **Main Executable (`Payload/LngSi.app/LngSi`):** `7,676,144` bytes, Mach-O 64-bit (`magic=0xfeedfacf`), ARM64 (`cputype=0x100000c`), `ncmds=106`, `MinOS=15.0.0`, `HasCodeSig=True`
- **`LC_RPATH`:** `['/usr/lib/swift', '@executable_path/Frameworks', '@loader_path/Frameworks']`
- **Embedded Frameworks (`27`):** `UnityFramework.framework` (`162,295,888` bytes, Mach-O ARM64 `0xfeedfacf`), `EOSSDK.framework`, `FBAudienceNetwork.framework`, `FirebaseCore.framework`, `FirebaseCrashlytics.framework`, v.v.
- **Addressables:** `0` entries under `StreamingAssets/aa`
- **IL2CPP Metadata (`global-metadata.dat`):** `23,747,868` bytes, `magic=0xfab11baf`, version `31`, `28,646` TypeDefinitions.

## 2. Verified Target Symbols (`global-metadata.dat`)
- **Ads:** `PlayFabCustomDataKey.RemoveAds` (`711`), `DataAdmin.IsAllowShowInterstitialAds` (`1161`), `HomeController.ButtonRemoveAds`/`RemoveAdsClick` (`2188`), `AdsAnnouncePopup` (`3175`: `_btnBuyRemoveAds`, `_btnWatchAds`, `OnWatchAds`), `EndMatchAdSetting` (`1071`), `Helios.Ads.AdsManager` (`7679`).
- **Roles:** `PlayerPublic` (`5946`), `PlayerPrivate` (`5944`), `PlayerWerewolf` (`5952`), `PlayerVampire` (`5950`), `PlayerCupid` (`5936`), `PlayerReaper` (`5948`), `PlayerBomber` (`5933`), `PlayerLittleGirl` (`5941`), `WerewolfLinkedRevealData` (`5961`), `PlayerController` (`2741`), `GameAbilityController` (`4131`), `GameRole.GangCode` (`5988`).
- **Voice / Mute / IdxTo / Throw:** `InGameDataAdmin.lsSeatDead` (`4293`), `UpdateHellChannelPatch` (`4023`), `BlockVoiceMuteController` (`152`), `WwvVoiceClient` (`23043`), `seatIdxTo` (`4145`/`4157`/`4161`), `ItemThrow` (`5434`), `ThrowItemsModel` (`5444`), `SendThrowItem` (`4023`).
