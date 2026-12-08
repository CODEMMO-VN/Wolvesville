# HIDDEN ROLES — DEEP IL2CPP DATA-FLOW INVESTIGATION
**Workspace:** `C:\Users\ADMIN\Downloads\GAME\TEST`  
**Binary Metadata Analyzed:** `Payload/LngSi.app/Data/Managed/Metadata/global-metadata.dat` (`magic=0xfab11baf`, `version=31`, `size=23,747,868` bytes, `28,646` TypeDefinitions)  
**Git Commit Base:** `b78c036` (`main`)

---

## 1. Sơ đồ kiến trúc dữ liệu Role (Từ bằng chứng IL2CPP)

```
ServerGamePlay.Hubs.Game (Server Hub)
  ├── Transfer DTOs (Public vs Private Separation)
  │     ├── ServerGamePlay.Hubs.Game.Model.Transfer.PlayerPublic     (dữ liệu công khai)
  │     ├── ServerGamePlay.Hubs.Game.Model.Transfer.PlayerPrivate    (dữ liệu riêng tư / role)
  │     ├── PlayerWerewolf / PlayerVampire / PlayerCupid / PlayerBomber / PlayerReaper / PlayerLittleGirl
  │     └── WerewolfLinkedRevealData                                 (dữ liệu tiết lộ đồng minh/liên kết)
  ├── Enums
  │     ├── ServerGamePlay.Hubs.Game.Enums.AbilityCode               (mã kỹ năng)
  │     ├── ServerGamePlay.Hubs.Game.Enums.Stage                     (trạng thái trận)
  │     └── GameRole.GangCode                                        (phe / vai trò)
  ▼ (SignalR / Hub Sync -> Client)
Client Controllers
  ├── PlayerController (Type[2741], 278 methods): RevealRoleNow, RevealRoleOriginal, get_isDead/set_isDead, InvokeAbility
  ├── GameAbilityController (Type[4131], 103 methods): SetupAbilityButtons, CheckPlayerIsDead
  ├── HomeController (Type[2188], 330 methods): SetGameRole, GetGameRole
  ├── TimeSystemStageEvent (Type[3953]) & SignalStartShowPlayerRole (Type[4352])
  └── Helios.IngamePlayerInfoOverlayView (Type[6902]): Profile công khai (BtnViewPlayerProfile_OnClicked, MuteClicked, Report)
  ▼ (Authorized Test Feed ONLY — BLOCKED hiện tại)
AdsControl TEST Module
  └── TestDataProvider -> RoleDataValidator -> PlayerRoleRepository -> HiddenRolesManager -> HiddenRolesPresenter -> AdsControlPanel (TEST Tab)
```

---

## 2. Danh sách Symbol và Ý nghĩa đã xác minh từ `global-metadata.dat`

| Symbol | Declaring Type / Index | Vai trò trong kiến trúc | Điều chưa thể kết luận từ metadata |
|---|---|---|---|
| `GameRole.GangCode` | `Type[5988] GameRole.GangCode` | Enum định danh phe/vai trò (`Unknown`, `None`, `Villager`, `Werewolf`, `Killer`, `Fool`, `Cupid`, `HeadHunter`, `Augur`, `Vampire`, `ArmorMan`, `Bomber`, `Reaper`, `Inspector`). | Giá trị số nguyên map với server JSON nếu server dùng string hay int. |
| `GetGameRole` / `SetGameRole` | `Type[2188] .HomeController` | Method trên `HomeController` (330 methods) đọc/gán vai trò cục bộ hoặc cấu hình role ở client. | Tham số cụ thể và thời điểm được gọi trong IL2CPP machine code. |
| `AbilityCode` | `Type[5974] ServerGamePlay.Hubs.Game.Enums.AbilityCode` | Enum mã kỹ năng dùng trong `ServerGamePlay.Hubs.Game`. | Danh sách đầy đủ các case của enum. |
| `CastAbilityData` | `Type[5973] ...ClientRequest.CastAbilityData` & `Type[5977] ...Enums.CastAbilityData` | DTO yêu cầu kích hoạt kỹ năng gửi từ client lên Hub. | Payload JSON/MessagePack thực tế trên dây mạng. |
| `AbilityId`, `AbilityDay`, `AbilityNight`, `AbilityNightSecond`, `AbilityVillageVoting`, `AbilityTarget1`, `AbilityTarget2` | Chuỗi metadata v31 (`global-metadata.dat`) | Định danh kỹ năng và pha sử dụng (Ngày / Đêm / Bỏ phiếu) cùng mục tiêu 1, 2. | Lớp C# cụ thể chứa từng field (chưa dump toàn bộ `UnityFramework` ARM64). |
| `RevealRoleNow`, `RevealRoleOriginal` | `Type[2741] .PlayerController` | Method hiển thị/tiết lộ vai trò trên `PlayerController` trong trận. | Điều kiện gọi (chỉ gọi khi nhận packet reveal hay có thể bị kích hoạt sớm). |
| `get_isDead`, `set_isDead` | `Type[2741] .PlayerController` | Trạng thái sống/chết của người chơi trong trận. | Có tự động kích hoạt reveal role khi chết hay chờ server gửi. |
| `CheckPlayerIsDead` | `Type[4131] .GameAbilityController` | Kiểm tra trạng thái sống/chết trước khi bật nút kỹ năng. | Logic chi tiết trong `UnityFramework`. |
| `SignalStartShowPlayerRole` | `Type[4352] .SignalStartShowPlayerRole` | Signal/event báo hiệu bắt đầu pha hiển thị vai trò người chơi. | Payload đi kèm signal này. |
| `TimeSystemStageEvent` | `Type[3953] .TimeSystemStageEvent` | Event chuyển giai đoạn thời gian (`Waiting`, `RolePick`, `Night`, `Day`, `Voting`, `End`...). | Cách client đồng bộ nếu reconnect giữa trận. |
| `_playerRole` | Chuỗi metadata v31 | Field lưu vai trò người chơi ở tầng client. | Khả năng chứa role của người chơi khác hay chỉ local/revealed players. |

---

## 3. Phân biệt dữ liệu Profile và Hidden Role

- **Dữ liệu Profile công khai (`Helios.IngamePlayerInfoOverlayView`, Type[6902]):** Chỉ chứa các thao tác xã hội/hiển thị tài khoản (`BtnViewPlayerProfile_OnClicked`, `BtnViewPlayerProfile_OnClickedAsync`, `BtnReport_OnClicked`, `BtnAddFriend_OnClicked`, `MuteClicked`, `SetStatusMic`, `OnAvatarDownloadCompleted`). Không chứa `GameRole` hay `AbilityCode`.
- **Dữ liệu Hidden Role (`ServerGamePlay.Hubs.Game.Model.Transfer.PlayerPrivate` vs `PlayerPublic`):** Game tách rõ hai DTO truyền tải: `PlayerPublic` cho thông tin công khai trong phòng và `PlayerPrivate` (cùng các DTO đặc thù như `PlayerWerewolf`, `PlayerVampire`, `WerewolfLinkedRevealData`) cho dữ liệu vai trò bí mật.

---

## 4. Luồng dữ liệu hiện có trong `TEST`

`Authorized Test Data Source (BLOCKED)` → `TestDataProvider` (`NSURLSession` + JSON parser) → `RoleDataValidator` (`Error`/`Stale`/`Unknown`) → `PlayerRoleRepository` (`dispatch_queue_t`, `beginMatchSession:`, `replaceRecords:forMatchId:`) → `HiddenRolesManager` (`showAllPlayerRoles` ON/OFF) → `HiddenRolesPresenter` → `AdsControlPanel` (`TEST` tab).

---

## 5. Phần đã triển khai đúng vs Phần mới chỉ là UI / Skeleton

- **Đã triển khai đúng (Source Code + Python Unit Tests):**
  - `HiddenRolesModels` (`playerId`, `displayName`, `roleId`, `roleDisplayName`, `faction`, `roleAbility`, `roleStatus`, `isLocalPlayer`, `matchId`, `timestamp`, `verificationStatus`).
  - `RoleDataValidator` (không bao giờ thăng cấp `UNKNOWN` thành `VERIFIED`, đánh dấu `STALE` khi lệch `matchId` hoặc quá 120s, đánh dấu `ERROR` khi thiếu `playerId`/`matchId`).
  - `PlayerRoleRepository` (cô lập trận đấu khi đổi `matchId`, xóa người rời trận qua `replaceRecords:forMatchId:`, tìm kiếm theo tên/role/faction/ID).
  - `AdsControlPanel` tab `TEST`: công tắc **`SHOW ALL HIDDEN ROLES: ON / OFF`**, tìm kiếm, danh sách người chơi, khung chi tiết đủ 7 trường, theme Đen/Trắng.
- **Phần còn thiếu / chỉ có khung chờ:**
  - `TestDataProvider`: đã có parser JSON & HTTPS client, nhưng **chưa có URL staging/test thực tế** nên luôn trả `Unavailable`.
  - `HiddenRolesManager`: chưa có cơ chế tự động poll/cập nhật trong trận khi `SHOW ALL = ON` (hiện chỉ chạy khi bấm nút `Refresh`).

---

## 6. Đánh giá 4 khả năng (Section 4)

| Mục | Khả năng | Có thể thực hiện? | Bằng chứng & Điều kiện cần |
|---|---|---|---|
| **A** | Hiển thị Role của tài khoản hiện tại | **Có thể (trong runtime iOS với hook hợp lệ hoặc test feed)** | Metadata xác nhận `HomeController.GetGameRole` / `SetGameRole` và `PlayerPrivate` tồn tại cho local player; chưa chạy thực tế trên iPhone. |
| **B** | Hiển thị Role của người chơi khác nếu nguồn kiểm thử cung cấp dữ liệu | **Có thể về mặt kiến trúc** | `TestDataProvider` → `RoleDataValidator` → `PlayerRoleRepository` → `TEST UI` đã hỗ trợ đầy đủ nhiều người chơi và `isLocalPlayer = NO`, nhưng **BLOCKED** do chưa có `WolvesvilleAuthorizedTestFeedURL`. |
| **C** | Hiển thị Role của tất cả người chơi trong phiên staging được cấp quyền | **BLOCKED (Chưa có môi trường staging)** | Cần Wolvesville cấp staging endpoint, token và test accounts. |
| **D** | Xác minh lỗ hổng tiết lộ Role trong môi trường staging | **BLOCKED (Chưa có môi trường staging)** | Chỉ kiểm chứng an toàn được khi chạy trong phòng test staging để kiểm tra xem `PlayerPublic` / `NoticeGangCodeEvent` / `PlayerController.RevealRoleNow` có rò rỉ dữ liệu trước `Stage.End` hay không. |

---

## 7. Điều kiện cần từ Wolvesville & Bước tiếp theo

1. **Từ Wolvesville:** Cung cấp `WolvesvilleAuthorizedTestFeedURL` (`https://...` trả `matchId`, `matchState`, `players[]` gồm `playerId`, `displayName`, `roleId`, `roleDisplayName`, `faction`, `roleAbility`, `roleStatus`, `isLocalPlayer`), token xác thực và tài khoản phòng test staging.
2. **Bước kỹ thuật tiếp theo:** Sau khi có endpoint, bổ sung timer auto-refresh an toàn trong `HiddenRolesManager` (chỉ chạy khi `showAllPlayerRoles == YES` và đang mở tab `TEST`) và chạy kiểm thử trực tiếp trên iPhone thật với artifact ARM64.
