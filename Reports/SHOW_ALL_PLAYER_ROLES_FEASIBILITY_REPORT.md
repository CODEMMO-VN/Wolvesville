# DEEP FORENSIC RESEARCH — SHOW ALL PLAYER ROLES (`Làng Sói 5.40.1196`)

- **Mode:** `RESEARCH_ONLY_NO_CODE_CHANGES`
- **Target IPA:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`)
- **Binary / Metadata:** `UnityFramework` ARM64 (`LC_UUID: C7D3AED6-EC35-31EC-B0A9-D8678A884E79`), `global-metadata.dat` v31
- **Skills Applied:** `systematic-debugging`, `code-review-checklist`, `testing-patterns` (`C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\`)

---

## 1. Executive Summary & 2. Verdict

### Kết luận thẳng thắn: **`DISPLAY-ONLY` (đối với người chơi ẩn trong trận Production) / `FEASIBLE WITH CONDITIONS` (đối với dữ liệu được server cấp cho client hoặc test fixture)**

- **Cơ chế hiển thị lên Player Card (`ShowRevealRoleUI`) VẪN HOẠT ĐỘNG:** Toàn bộ các symbol, field và ARM64 prologue của `PlayerController`, `PlayerData`, `AssetsManager.GetIcon`, `GameObject.SetActive`, `UI.Image.set_sprite` đều tồn tại chính xác trong bản `5.40.1196`.
- **NHƯNG dữ liệu role của những người chơi khác (chưa lộ) KHÔNG TỒN TẠI trên client trong trận production:** Server Wolvesville giữ kín role ở phía server. Client chỉ nhận `PlayerData.roleCode` (`> 1`) cho chính mình, đồng đội cùng kênh bí mật (Sói/Ma Cà Rồng/Cupid/Reaper), người đã chết/bị lộ công khai (`PlayerInfoData.rolePublic`), hoặc kết quả soi trực tiếp của bản thân.
- Vì vậy, **không thể** dùng client-side mod để "nhìn xuyên" role ẩn của tất cả người chơi đối phương trong trận production. Với các đối thủ chưa lộ, tính năng ở trạng thái **`DISPLAY-ONLY`** (chỉ hiển thị được khi có dữ liệu từ feed/fixture được cấp quyền hoặc dữ liệu hợp lệ mà server thực sự gửi về client).

---

## 3. Symbol & RVA Hiện tại Đã Xác minh (`5.40.1196`)

| Class (`TypeDefIndex`) | Method | RVA (Verified `script.json` + ARM64) | Signature |
|---|---|---|---|
| `PlayerController` (`2741`) | `ShowRevealRoleUI` | `0x53CCC68` | `void (PlayerController_o*, const MethodInfo*)` |
| `PlayerController` (`2741`) | `RevealRoleNow` | `0x53CCA70` | `void (PlayerController_o*, const MethodInfo*)` |
| `PlayerController` (`2741`) | `RevealRoleOriginal` | `0x53CCE54` | `void (PlayerController_o*, const MethodInfo*)` |
| `PlayerController` (`2741`) | `ShowRevealRoleOriginalUI` | `0x53CD014` | `void (PlayerController_o*, const MethodInfo*)` |
| `PlayerController` (`2741`) | `get_isDead` | `0x53C5534` | `bool (PlayerController_o*, const MethodInfo*)` |
| `AssetsManager` (`97`) | `GetIcon` | `0x51ADD34` | `UnityEngine_Sprite_o* (AssetsManager_o*, System_String_o*, const MethodInfo*)` |
| `DataAdmin` | `SetGameRole` / `GetGameRole` | `0x52D1BC0` / `0x52D1C4C` | `static void SetGameRole(RoleCode)` / `static RoleCode GetGameRole()` *(role lobby, không phải card trận)* |
| `UnityEngine.GameObject` | `SetActive` / `get_activeSelf` | `0x6A80ED0` / `0x6A80FE8` | `void (bool)` / `bool ()` |
| `UnityEngine.UI.Image` | `get_sprite` / `set_sprite` | `0x6BA71D4` / `0x6B97AB8` | `Sprite ()` / `void (Sprite)` |

---

## 4. Field & Offset Hiện tại Đã Xác minh (`5.40.1196`)

- `PlayerController` (`2741`): `playerData` (`0x30`), `isMine` (`0x50`), `_goMaskRoleRevealed` (`0xC8`), `_imgRoleRevealed` (`0xD0`), `SeatIndex` (`0x120`), `_assetsManager` (`0x458`).
- `PlayerData` (`2742`): `id` (`0x20`), `displayName` (`0x28`), `roleCode` (`0x38`, `RoleCode` `5987` giá trị `2..51`), `roleCodeOriginal` (`0x40`), `isSilencerMuted` (`0x54`).
- `InGameDataAdmin` (`4293`): `lsPlayerController` (`0x58`, `PlayerController[]`), `gameStage` (`0x78`), `isQuitting` (`0x159`), `abilityDay` (`0x88`), `abilityNight` (`0x8C`), `abilityNightSecond` (`0x90`), `nbSeatVoteChoose` (`0x9C`), `nbSeatChoose1` (`0xA0`), `nbSeatChoose2` (`0xA4`).

---

## 5. Sơ đồ Luồng Dữ liệu Role & 6. Sơ đồ Hiển thị Player Card

```text
[Server Authorization]
  ├─ Local Player / Public Reveal / Same Secret Team / Investigate Result
  │     -> RealtimeServerPortal (OnUpdatePublicData / OnUpdateWerewolfData / ResponseAbility*)
  │     -> InGameEventManager -> PlayerController.playerData.roleCode (> 1)
  │     -> PlayerController.ShowRevealRoleUI() -> _assetsManager.GetIcon(...) -> _imgRoleRevealed.set_sprite + _goMaskRoleRevealed.SetActive(true)
  └─ Unrevealed Opposing Players (Production)
        -> Server omits roleCode -> PlayerInfoData.rolePublic == RoleCode.Unknown (1)
        -> Client has NO hidden role data -> Toolkit reports SERVER_PROTECTED / ROLE_DATA_UNAVAILABLE
```

---

## 7. Bảng Phân loại Nguồn Dữ liệu (Client DTO Audit `5.40.1196`)

| Model | Trường role | Nguồn dữ liệu | Phạm vi được phép xem | Bằng chứng (`dump.cs`) |
|---|---|---|---|---|
| `PlayerPublic` / `PlayerPrivate` | *(Không tồn tại)* | N/A | N/A | Không có trong `5.40.1196` (đã thay bằng `PlayerInfoData`) |
| `PlayerInfoData` (`2745`) | `rolePublic` (`0x34`), `roleOriginal` (`0x38`) | `OnUpdatePublicData` / `OnUpdatePrivateData` | Chỉ chính mình (private) hoặc người đã chết/lộ công khai (public); người chưa lộ = `Unknown (1)` | `TypeDefIndex: 2745` |
| `PlayerWerewolfData` (`2747`) | `roleNow` (`0x1C`) | `OnUpdateWerewolfData` | Chỉ client thuộc phe Sói | `TypeDefIndex: 2747` |
| `PlayerVampireData` (`2749`) | `roleNow` (`0x18`) | `OnUpdateVampireData` | Chỉ client thuộc phe Ma Cà Rồng | `TypeDefIndex: 2749` |
| `PlayerCupidData` (`2748`) | `roleNow` (`0x18`) | `OnUpdateCupidData` | Chỉ Cupid / cặp đôi | `TypeDefIndex: 2748` |
| `PlayerReaperData` (`2752`) | `roleNow` (`0x18`) | `OnReaperDataUpdate` | Chỉ client thuộc phe Reaper | `TypeDefIndex: 2752` |
| `PlayerBomberData` (`2751`) | *(Không có trường role)* | `OnBomberDataUpdate` | Chỉ `seatIndex` (`0x10`), `infectedAbility` (`0x14`) | `TypeDefIndex: 2751` |
| `PlayerLittleGirlData` (`2750`) | *(Không có trường role)* | `OnLitteGirlDataUpdate` | Chỉ `seatIndex` (`0x10`), `werewolfVotedCount` (`0x14`) | `TypeDefIndex: 2750` |
| `WerewolfLinkedRevealData` (`5961`) | `targetRole` (`0x14`) | `ResponseAbilityWerewolfLinkedReveal` (`0x557AEF8`) | Chỉ mục tiêu đã được Sói Tiên Tri / Linked soi | `TypeDefIndex: 5961` |

---

## 8. Vấn đề Lifecycle & Crash Risk

- **Waiting (`1`) / RolePick (`2`) / End (`8, 10`):** Trong pha `RolePick`, `_imgRoleRevealed`, `_goMaskRoleRevealed` và `_assetsManager` có thể chưa khởi tạo xong; gọi `ShowRevealRoleUI()` ở pha này dễ gây crash -> Toolkit hiện tại đã defer (`cardStage < 3 || cardStage == 8 || cardStage == 10`) và kiểm tra `isUnityObjectAlive:`.
- **Chuyển trận / Destroy:** Cần kiểm tra `m_CachedPtr != NULL` (`isUnityObjectAlive:`) và danh tính `playerId` + `pcPtr` trước khi mutate card.

---

## 9. Test Matrix (`T01`–`T10`)

| Test | Điều kiện | Mục tiêu | Kết quả thực tế |
|---|---|---|---|
| `T01` | Metadata hiện tại | Xác minh symbol và offset | `PASS` (Static/Metadata audit `dump.cs` v31) |
| `T02` | Binary hiện tại | Xác minh RVA và signature | `PASS` (`script.json` + ARM64 prologue `UnityFramework`) |
| `T03` | Player card fixture | Kiểm tra luồng hiển thị | `PASS` (Unit/Integration simulation `test_adscontrol_logic.py`) / `UNVERIFIED_DEVICE` |
| `T04` | Role fixture hợp lệ | Kiểm tra mapping role icon | `PASS` (`RoleCode 2..51` + `ShowRevealRoleUI` wiring) / `UNVERIFIED_DEVICE` |
| `T05` | Phase chuyển đổi | Kiểm tra lifecycle | `PASS` (Unit tests `RolePick(2)` / `End(8,10)` guards) / `UNVERIFIED_DEVICE` |
| `T06` | Player card refresh | Kiểm tra cập nhật UI | `PASS` (Unit simulation) / `UNVERIFIED_DEVICE` |
| `T07` | Reconnect test fixture | Kiểm tra đồng bộ lại UI | `PASS` (Unit simulation) / `UNVERIFIED_DEVICE` |
| `T08` | Object chưa khởi tạo | Kiểm tra chống crash | `PASS` (Static audit `isUnityObjectAlive:` + stage guard) |
| `T09` | Object bị destroy | Kiểm tra cleanup | `PASS` (Static audit `restoreTrackedCardEntry:` + `pcPtr` check) |
| `T10` | Dữ liệu role không có sẵn | Kiểm tra trạng thái unavailable | `PASS` (Ghi nhận `SERVER_PROTECTED` / `Unknown`, không giả mạo) |

---

## 10–12. Những gì còn thiếu, Kiến trúc Đề xuất & Bằng chứng

- **Còn thiếu:** Dữ liệu role của đối thủ chưa lộ từ phía server (không tồn tại trên client production; chỉ có thể test full 16 card qua `WolvesvilleAuthorizedTestFeedURL` hoặc trên iPhone với đồng đội/người đã lộ/kết quả soi).
- **Nếu giữ lại trong Toolkit:** Giữ đúng bản chất là **Card Role Visualizer** cho (a) role hợp lệ server đã gửi cho client (bản thân, đồng đội bí mật, người chết, kết quả soi) và (b) authorized staging fixture — tuyệt đối không tuyên bố có thể đọc role ẩn của đối thủ trong trận production.
