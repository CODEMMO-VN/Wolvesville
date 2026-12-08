# HIDDEN ROLES DATA SOURCE REPORT
**Project:** `TEST` (`AdsControl.dylib` — Làng Sói 5.40.1196, `com.Heallios.WerewolvesVoiceOnline`)  
**Status:** `BLOCKED: NO AUTHORIZED ROLE DATA SOURCE`

---

## 1. Phase 1 Verification Answers

| # | Question | Verified Status |
|---|---|---|
| 1 | Nguồn dữ liệu nằm ở đâu? | **Chưa có** trong workspace hoặc cấu hình runtime (`WolvesvilleAuthorizedTestFeedURL` / `HiddenRolesAuthorizedFeedURL` chưa được cấp). |
| 2 | Ai cung cấp? | Cần **Wolvesville / Heallios** cung cấp endpoint kiểm thử chính thức hoặc debug interface được ủy quyền. |
| 3 | Dữ liệu có chứa vai trò của người chơi khác không? | **Chưa thể xác minh** khi chưa có payload thực từ nguồn kiểm thử được cấp phép. |
| 4 | Có định danh trận đấu (`matchId`) không? | Parser trong `TestDataProvider.m` đã thiết kế sẵn trường `matchId` (bắt buộc bởi `RoleDataValidator.m`), nhưng **chưa có dữ liệu thực**. |
| 5 | Có timestamp không? | `HiddenRolePlayerRecord.timestamp` và `RoleDataValidator` (`maxAgeSeconds = 120.0`) đã sẵn sàng kiểm tra độ tươi dữ liệu. |
| 6 | Dữ liệu có được cập nhật trong khi trận đấu diễn ra không? | **Chưa thể kiểm thử** trên phiên thực do thiếu nguồn dữ liệu. |
| 7 | Có tài liệu hoặc xác nhận về quyền truy cập không? | **Chưa có** thông số kỹ thuật API/token cho dữ liệu vai trò ẩn trong workspace. Không suy diễn quyền truy cập dữ liệu bí mật production từ xác nhận kiểm thử chung. |
| 8 | Có cách xác minh dữ liệu không bị cũ hoặc nhầm trận không? | Có ở tầng code: `RoleDataValidator` đối chiếu `expectedMatchId` và `age > maxAgeSeconds` (đánh dấu `STALE`), và `PlayerRoleRepository.beginMatchSession:` xóa sạch dữ liệu trận cũ khi `matchId` đổi. |

---

## 2. End-to-End Pipeline Status

```
[BLOCKED: Authorized Test Data Source]
  -> TestDataProvider (Source Implemented, HTTPS JSON parser + Unavailable guard)
  -> RoleDataValidator (Source Implemented, Error / Stale / Unknown enforcement)
  -> PlayerRoleRepository (Source Implemented, thread-safe dispatch_queue_t + match isolation)
  -> HiddenRolesManager (Source Implemented, lifecycle & selection coordinator)
  -> HiddenRolesPresenter (Source Implemented, Dashboard / Row / Detail / Report formatter)
  -> AdsControlPanel TEST Tab (Source Implemented, Dark Glass UI + Search + Export)
```

---

## 3. Information Required from Wolvesville to Unblock

1. **Authorized Test Endpoint / Debug Interface URL** (`https://...`) trả về JSON snapshot trận test (`matchId`, `matchState`, `players[]` với `playerId`, `displayName`, `roleId`, `roleDisplayName`, `faction`).
2. **Test Authentication Mechanism** (Bearer token / test session header / mTLS hoặc cấu hình môi trường test riêng).
3. **Test Match Environment** (tài khoản test và phòng chơi test có nhiều người chơi thử nghiệm).
