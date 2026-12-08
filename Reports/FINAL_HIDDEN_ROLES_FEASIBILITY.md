# FINAL HIDDEN ROLES FEASIBILITY AUDIT — PLAYERPRIVATE / ROLE DATA
**Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST`  
**Metadata Source:** `Payload/LngSi.app/Data/Managed/Metadata/global-metadata.dat` (`magic=0xfab11baf`, `version=31`, `28,646` types, `fieldsOffset=0x00fa6b08`)  
**Git Commit Base:** `2c37345` (`main`)

---

## 1. Metadata Verification (9 DTOs trong `ServerGamePlay.Hubs.Game.Model.Transfer`)

| Type Index | Namespace & Class | ParentIdx | Fields Count | Exact Field List (`global-metadata.dat`) | Methods |
|---|---|---|---|---|---|
| `5946` | `ServerGamePlay.Hubs.Game.Model.Transfer.PlayerPublic` | `36991` | `19` | `value__`, `SeatIndex`, `PeerId`, `IsOnline`, `VillagerVotingIndex`, `VillagerVotedCount`, `IsAlive`, `DeadCause`, **`RolePublic`**, `IsWinner`, `DeadAtIteration`, `DeadStage`, `PublicInfected`, **`RoleOriginalPublic`**, `TargetGangCode`, **`GangPublic`**, `ArmorManScarCount`, `AugurStarCount`, `IsVotedBySoul` | `0` |
| `5944` | `ServerGamePlay.Hubs.Game.Model.Transfer.PlayerPrivate` | `36991` | `35` | `value__`, `SeatIndex`, `VoiceChannel`, **`RoleNow`**, **`AbilityDay`**, **`AbilityNight`**, `AbilityTarget1`, `InfectingAbility`, `InfectingTarget`, `InfectedAbility`, `AbilityTarget2`, `RolePlayerInfo`, `PermanentAbilityTarget1`, `PermanentTargetGangCode`, **`GangNow`**, `ArmorManScarCount`, `SantaClausLastSendIteration`, `SantaClausTotalGiftSent`, `VampireRemainBite`, `IsCastingNoTargetAbility`, `LastNightPrimaryAbilityTarget`, `CastedAbilityToNight`, **`AbilityNightSecond`**, `PermanentTargetDayCount`, `AugurStarCount`, `LawyerRemainChance`, `BlasterBombRemainingTurn`, `PersistentAbilityTarget1`, `KillerKnifeCount`, `SoulIsGhostEligible`, `SoulHasUsedBroadcast`, `PumpkinJackLastSpinIteration`, `PumpkinJackTotalSpinUsed`, `PumpkinJackSpinRemain`, `PumpkinJackNightsUntilNextSpin` | `0` |
| `5952` | `ServerGamePlay.Hubs.Game.Model.Transfer.PlayerWerewolf` | `36991` | `6` | `value__`, `SeatIndex`, `WerewolfVotingIndex`, `WerewolfVotedCount`, **`RoleNow`**, `InfectedAbility` | `0` |
| `5950` | `ServerGamePlay.Hubs.Game.Model.Transfer.PlayerVampire` | `36991` | `4` | `value__`, `SeatIndex`, **`RoleNow`**, `InfectedAbility` | `0` |
| `5936` | `ServerGamePlay.Hubs.Game.Model.Transfer.PlayerCupid` | `36991` | `4` | `value__`, `SeatIndex`, **`RoleNow`**, `InfectedAbility` | `0` |
| `5933` | `ServerGamePlay.Hubs.Game.Model.Transfer.PlayerBomber` | `36991` | `3` | `value__`, `SeatIndex`, `InfectedAbility` | `0` |
| `5948` | `ServerGamePlay.Hubs.Game.Model.Transfer.PlayerReaper` | `36991` | `4` | `value__`, `SeatIndex`, **`RoleNow`**, `InfectedAbility` | `0` |
| `5941` | `ServerGamePlay.Hubs.Game.Model.Transfer.PlayerLittleGirl` | `36991` | `3` | `value__`, `SeatIndex`, `WerewolfVotedCount` (không có `RoleNow`) | `0` |
| `5961` | `ServerGamePlay.Hubs.Game.Model.Transfer.WerewolfLinkedRevealData` | `45574` | `2` | `seatIndex`, `targetRole` | `.ctor` |

> **Lưu ý kỹ thuật:** Sự tồn tại của các DTO trên trong `global-metadata.dat` của client chỉ chứng minh schema giải mã phía client; **không** đồng nghĩa server gửi `PlayerPrivate` của người chơi khác xuống client.

---

## 2. Client / Server Data Boundary

| Loại dữ liệu | DTO / Nguồn | Bằng chứng trong Client vs Server |
|---|---|---|
| **Public Player Data** | `PlayerPublic` (`SeatIndex`, `PeerId`, `IsOnline`, `IsAlive`, `DeadCause`, `RolePublic`, `GangPublic`) | Có schema client; gửi cho mọi người chơi trong trận. `RolePublic` / `GangPublic` chỉ có giá trị khi đã công khai theo luật game. |
| **Private Player Data** | `PlayerPrivate` (`RoleNow`, `GangNow`, `AbilityDay`, `AbilityNight`, `AbilityNightSecond`, `AbilityTarget1/2`) | Có schema client để giải mã gói tin riêng của tài khoản hiện tại. |
| **Local Player Role** | `PlayerPrivate.RoleNow` / `HomeController.GetGameRole` | Tồn tại phía client cho chính tài khoản đang đăng nhập. |
| **Other Player Role** | `PlayerPrivate` của người chơi khác | **Nằm phía Server.** Client chỉ nhận được nếu: (1) đã công khai qua `PlayerPublic.RolePublic`, (2) cùng phe/liên kết qua DTO hẹp (`PlayerWerewolf`, `PlayerVampire`, `PlayerCupid`, `PlayerReaper`, `WerewolfLinkedRevealData`), hoặc (3) qua nguồn test/staging được cấp quyền. |
| **Role Reveal Data** | `PlayerPublic.RolePublic`, `RoleOriginalPublic`, `WerewolfLinkedRevealData`, `PlayerController.RevealRoleNow` | Cập nhật khi có sự kiện reveal hợp lệ hoặc kết thúc trận. |
| **Ability Data** | `PlayerPrivate.AbilityDay`, `AbilityNight`, `AbilityNightSecond`, `CastAbilityData` | Dữ liệu kỹ năng nằm trong `PlayerPrivate` (cá nhân) và `CastAbilityData` (request gửi lên server). |

---

## 3. Authorized Staging Verification

- **Trạng thái:** **`BLOCKED — MISSING AUTHORIZED STAGING / TEST FEED`**
- **Điều kiện cần từ Wolvesville để xác minh:**
  1. Staging endpoint (`WolvesvilleAuthorizedTestFeedURL` HTTPS) + token xác thực.
  2. Tài khoản phòng test staging có nhiều người chơi thật.
  3. Xác nhận định dạng JSON trả về (`matchId`, `matchState`, `players[]` với `playerId`, `displayName`, `roleId`, `roleDisplayName`, `faction`, `roleAbility`, `roleStatus`, `isLocalPlayer`).

---

## 4. Show All Implementation Audit

| Module | Đánh giá thực tế |
|---|---|
| **Công tắc `SHOW ALL HIDDEN ROLES`** (`AdsControlPanel.m`) | **Hoạt động ở tầng UI/Manager:** Bật/tắt hiển thị, ẩn bảng và pause cập nhật UI khi `OFF` mà không xóa session trong repository. |
| **`HiddenRolesModels`** | **Hoàn chỉnh:** Đủ `playerId`, `displayName`, `roleId`, `roleDisplayName`, `faction`, `roleAbility`, `roleStatus`, `isLocalPlayer`, `matchId`, `timestamp`, `verificationStatus`. |
| **`TestDataProvider`** | **Khung HTTP/JSON đã hoàn chỉnh, thiếu nguồn thật:** Chờ `WolvesvilleAuthorizedTestFeedURL`; hiện trả `Unavailable` và `@[]`. |
| **`RoleDataValidator`** | **Hoạt động (Unit Tested):** Kiểm tra `Error` / `Stale` / `Unknown`, không bao giờ nâng `Unknown` thành `Verified`. |
| **`PlayerRoleRepository`** | **Hoạt động (Unit Tested):** Thread-safe, `beginMatchSession:` xóa trận cũ, `replaceRecords:forMatchId:` xóa người rời trận, `filteredRecordsWithQuery:` tìm kiếm. |
| **`HiddenRolesManager` & `HiddenRolesPresenter` & `TEST UI`** | **Hoạt động (Unit Tested + ARM64 Build Verified):** Chờ dữ liệu từ `TestDataProvider` và kiểm thử trên iPhone thật. |

---

## 5. Ba Kết luận Cuối cùng (Section 5)

- **A. Có thể hiển thị Role của tài khoản hiện tại không?**  
  **CÓ (về mặt kiến trúc client & dữ liệu).** Metadata xác nhận client nhận `PlayerPrivate` (`RoleNow`, `GangNow`, `AbilityDay`, `AbilityNight`) và `HomeController.GetGameRole` cho tài khoản hiện tại. *(Chưa chạy xác minh trực tiếp trên iPhone thật).*

- **B. Có thể hiển thị Role của những người chơi khác từ dữ liệu được cấp quyền không?**  
  **CÓ (về mặt kiến trúc `TEST` module), nhưng hiện bị `BLOCKED` do thiếu nguồn dữ liệu.** Pipeline `TestDataProvider` → `RoleDataValidator` → `PlayerRoleRepository` → `HiddenRolesManager` → `HiddenRolesPresenter` → `TEST UI` đã sẵn sàng nhận danh sách nhiều người chơi (`isLocalPlayer = NO`, `roleDisplayName`, `faction`, `roleAbility`, `roleStatus`) ngay khi Wolvesville cấp `WolvesvilleAuthorizedTestFeedURL`.

- **C. Có thể xác minh Show All trên toàn bộ người chơi trong một phiên staging không?**  
  **CHƯA THỂ XÁC MINH (`BLOCKED` + `DEVICE TEST NOT PERFORMED`).** Thiếu cả môi trường staging/test feed từ Wolvesville lẫn kiểm thử trực tiếp trên iPhone thật.
