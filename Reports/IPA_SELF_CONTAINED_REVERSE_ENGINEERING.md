# SELF-CONTAINED IPA REVERSE ENGINEERING — DEPENDENCY & FEASIBILITY CLASSIFICATION
**Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST`  
**Original IPA:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`, Build `54001196`)  
**Key Binaries Inspected:**
- `Payload/LngSi.app/Frameworks/UnityFramework.framework/UnityFramework` (`162,295,888` bytes, Mach-O ARM64 `magic=0xfeedfacf`)
- `Payload/LngSi.app/Data/Managed/Metadata/global-metadata.dat` (`23,747,868` bytes, IL2CPP v31 `magic=0xfab11baf`, `28,646` TypeDefinitions)
**Current Build Artifact:** `AdsControl-iOS-ARM64-Theos` (`256,000` bytes, Run `48117761901`, Commit `3ed840b`)

---

## 1. Phân biệt 5 tầng Bằng chứng Kỹ thuật

1. **Symbol tồn tại trong metadata (`LOCAL_IPA_DATA`):** Class/Method/Field có mặt trong `global-metadata.dat`.
2. **Logic thực sự có trong binary (`CLIENT_RUNTIME`):** Mã ARM64 nằm trong `UnityFramework` (nhưng `AdsControl.dylib` hiện là UIKit overlay độc lập, chưa gắn `il2cpp_runtime_invoke` hook vào `UnityFramework`).
3. **Dữ liệu client thực sự nhận:** Dữ liệu được truyền qua `PlayerPublic`, `PlayerPrivate` (cá nhân), `InGameDataAdmin`, `DataAdmin`, `WwvVoiceClient`.
4. **Dữ liệu chỉ tồn tại ở server (`SERVER_ONLY`):** `PlayerPrivate` của người chơi khác trước khi reveal, quyền SFU Voice Room (`AuthToken`), xác thực `PlayFabCustomDataKey.RemoveAds`, kiểm tra `ItemThrow.owned` & cooldown trên `SendThrowItem`.
5. **Dữ liệu có điều kiện (`AUTHORIZED_RUNTIME_TEST`):** Dữ liệu chỉ mở khi chạy trong môi trường staging / test account được cấp quyền.

---

## 2. Phân tích Từng Chức năng từ IPA (Không suy đoán External Dependency)

### A. Ads Control
- **Thành phần trong IPA:**
  - `PlayFabCustomDataKey` (`Type[711]`): field `RemoveAds`.
  - `DataAdmin` (`Type[1161]`): fields `_playfabManager`, `FIRST_TIME_SHOW_ADS_ANNOUNCE`, `REGULAR_CHECK_ADS_ANNOUNCE`; methods `IsAllowShowInterstitialAds`, `NeedToShowAdsAnnounce`.
  - `Helios.Ads.AdsManager` (`Type[7679]`): fields `_adsService`, `_dataAdmin`, `OnInterstitialAdsShow`; methods `ShowBannerAds`, `HideBannerAds`, `ShowRewardedVideoAds`, `ShowInterstitialAds`, `TestInterstitialAds`, `IsAdsAvailable`.
  - `RemoveAdsPopup` (`Type[3705]`): `_packageIdRemoveAds`, `_packageIdRemoveAdsOffer`.
- **Phân loại Dependency:**
  - `LOCAL_IPA_DATA` + `CLIENT_RUNTIME`: `DataAdmin.IsAllowShowInterstitialAds`, `Helios.Ads.AdsManager` có sẵn trong `UnityFramework`.
  - `SERVER_ONLY`: `PlayFabCustomDataKey.RemoveAds` được xác thực từ PlayFab UserData.
  - `AUTHORIZED_RUNTIME_TEST` / `EXTERNAL_DEPENDENCY`: Muốn kiểm chứng cơ chế test ads hợp lệ từ `AdsControl.dylib` mà không giả mạo entitlement cần API test hoặc hook được cấp quyền vào `DataAdmin` trong phiên test.
- **Khả năng test trên thiết bị:** `AdsControl` UI + `NWPathMonitor` test được trên iPhone; tắt/bật Ads thật trong game chưa gắn hook IL2CPP.

### B. Hidden Roles (`SHOW ALL PLAYER ROLES`)
- **Thành phần trong IPA:**
  - `PlayerPublic` (`Type[5946]`): `SeatIndex`, `PeerId`, `IsAlive`, `RolePublic`, `RoleOriginalPublic`, `GangPublic`.
  - `PlayerPrivate` (`Type[5944]`): `RoleNow`, `GangNow`, `AbilityDay`, `AbilityNight`, `AbilityNightSecond`.
  - `PlayerWerewolf` (`5952`), `PlayerVampire` (`5950`), `PlayerCupid` (`5936`), `PlayerReaper` (`5948`), `PlayerBomber` (`5933`), `PlayerLittleGirl` (`5941`), `WerewolfLinkedRevealData` (`5961`).
  - `PlayerController` (`2741`): `RevealRoleNow`, `RevealRoleOriginal`; `HomeController` (`2188`): `GetGameRole`, `SetGameRole`; `GameRole.GangCode` (`5988`).
- **Phân loại Dependency:**
  - `LOCAL_IPA_DATA` + `CLIENT_RUNTIME`: Schema DTO & Role của tài khoản hiện tại (+ đồng minh hẹp nếu có).
  - `SERVER_ONLY`: `PlayerPrivate` (vai trò bí mật) của những người chơi khác trước khi có sự kiện reveal hợp lệ.
  - `EXTERNAL_DEPENDENCY` + `AUTHORIZED_RUNTIME_TEST`: Bắt buộc phải có `WolvesvilleAuthorizedTestFeedURL` & staging test accounts từ Wolvesville để hiển thị toàn bộ người chơi khác trong trận đấu. Không thể tự lấy từ IPA offline.

### C. Voice Chat Khi Chết
- **Thành phần trong IPA:**
  - `InGameDataAdmin` (`Type[4293]`): `lsSeatDead`, `lsSeatDeadInPhase`.
  - `PlayerController` (`2741`): `get_isDead`, `set_isDead`.
  - `RealTimeManagerPortal` (`4023`): `UpdateHellChannelPatch`.
  - `GameMiscController` (`4165`): `_goFxMeDead`, `_goJoinMicMine`, `CheckShowMic`.
  - `Wwv.Voice.Internal.WwvVoiceClient` (`23043`), `WwvVoiceConfig` (`22644`).
- **Phân loại Dependency:**
  - `LOCAL_IPA_DATA` + `CLIENT_RUNTIME`: Trạng thái chết cục bộ (`lsSeatDead`, `get_isDead`) và client SFU (`WwvVoiceClient`).
  - `SERVER_ONLY`: Quyền tham gia Voice Room & `AuthToken` SFU khi chuyển sang kênh Hell/Dead.
  - `AUTHORIZED_RUNTIME_TEST`: Kiểm thử hành vi chuyển kênh cần phiên staging được cấp quyền.

### D. Voice Chat Khi Bị Câm
- **Thành phần trong IPA:**
  - `BlockVoiceMuteController` (`Type[152]`): `_isManuallyMuted`, `_sfuMutes`, `ApplyMute`, `TryStartSfuMute`, `MuteOnSfuAsync`, `CurrentSfuMute`, `IsManuallyMutedInGameWorld`.
  - `Wwv.Voice.IWwvVoice` (`22620`): `SetMuted`, `MutePeerAsync`, `UnmutePeerAsync`.
  - `Wwv.Voice.WwvVoiceErrorReason` (`22645`): `MicDenied`, `CannotMuteSelf`, `NotInRoom`, `RateLimited`.
- **Phân loại Dependency:**
  - `LOCAL_IPA_DATA` + `CLIENT_RUNTIME`: Local mute & peer-mute UI (`BlockVoiceMuteController`).
  - `SERVER_ONLY`: Server/SFU mute enforcement (`MutedUplink`, SFU peer mute state).
  - `AUTHORIZED_RUNTIME_TEST`: Không vượt quyền moderation; kiểm thử thực tế cần phiên staging.

### E. `IdxTo` (`seatIdxTo`)
- **Thành phần trong IPA:**
  - `<>c__DisplayClass169_0` (`4145`), `<OnShowItemThrowAsync>d__171` (`4157`), `<SantaClausGiftAsync>d__169` (`4161`): field `seatIdxTo`.
  - `PlayerPublic` (`5946`): `SeatIndex`; `RealTimeManagerPortal` (`4023`): `nbPlayers`.
- **Phân loại Dependency:**
  - `LOCAL_IPA_DATA` + `CLIENT_RUNTIME` + `LOCAL_CONFIGURATION`: Ý nghĩa (`seatIdxTo`), kiểu (`NSInteger`), phạm vi (`1..16`) và lưu `MiscSettings` hoàn toàn tự chủ không cần server.
  - `AUTHORIZED_RUNTIME_TEST`: Việc tiêu thụ `seatIdxTo` để gửi gói `SendThrowItem` phụ thuộc chức năng Spam Throw Item ở phiên staging.

### F. Spam Throw Item
- **Thành phần trong IPA:**
  - `InGameDataAdmin` (`4293`): `itemThrow`.
  - `ItemThrow` (`5434`): `item_id`, `quantity`, `owned`, `itemInstanceID`.
  - `ThrowItemsModel` (`5444`): `listThrowItems`, `GetThrowItemsList`.
  - `InGameEventManager` (`4325`): `OnPlayerWantToThrowItem`; `RealTimeManagerPortal` (`4023`): `SendThrowItem`, `ResponseThrowStuff`.
- **Phân loại Dependency:**
  - `LOCAL_IPA_DATA` + `CLIENT_RUNTIME`: Danh sách vật phẩm ném & event gửi lên Hub.
  - `SERVER_ONLY`: Xác thực `owned`, `quantity`, cooldown và trừ vật phẩm phía server.
  - `AUTHORIZED_RUNTIME_TEST`: Kiểm thử lặp có kiểm soát bắt buộc chạy trên staging test account.

---

## 3. Kiểm tra Artifact & Trạng thái iPhone

- **Artifact CI hiện tại:** `AdsControl-iOS-ARM64-Theos` (`256,000` bytes), Run `48117761901`, Commit `3ed840b`, `ARCHS := arm64`, `TARGET := iphone:clang:latest:14.0`, `AdsControl_FRAMEWORKS = UIKit Foundation QuartzCore CoreGraphics Network` (không phụ thuộc CydiaSubstrate).
- **Trạng thái trên iPhone thật:** `DEVICE TEST NOT PERFORMED` (chưa cài `.dylib` từ run `48117761901` lên thiết bị iOS vật lý).
