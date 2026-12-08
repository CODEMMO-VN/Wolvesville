# ROLE DATAFLOW ROOT CAUSE
**Code Commit:** `7b52ad1` | **CI Run:** `48124337794`

## 1. Root Cause
- `TestDataProvider.m` chưa gắn `Il2CppRuntimeBridge` để đọc `PlayerData.roleCode` từ các `PlayerController` hiện diện ở client.

## 2. Client/Server Role Availability Boundary (IPA Evidence)
- **Local Player (`isMine == YES`) & Teammate/Revealed (`roleCode > 1`):** Client có dữ liệu thật trong `PlayerData.roleCode` (từ `PlayerPrivate` / `PlayerWerewolf` / `PlayerPublic.RolePublic`) → gắn `HiddenRoleStatusVerified` (`VERIFIED`), nguồn `IL2CPP Local Player` hoặc `IL2CPP Client Runtime`.
- **Unrevealed Other Players (`isMine == NO && roleCode <= 1`):** Server không gửi `PlayerPrivate` xuống client → gắn `HiddenRoleStatusServerProtected` (`SERVER_PROTECTED`), `roleDisplayName = @"Unknown"`, nguồn `IL2CPP Client (Not Exposed)`. Không bao giờ bịa đặt role.

## 3. Fix Implemented
- `Source/Il2CppRuntimeBridge.m` + `Source/TestDataProvider.m` + `Source/HiddenRolesModels.h/.m`: map `roleCode` qua `roleNameForGangCodeValue:` (12 GangCodes + mở rộng), giữ `SERVER_PROTECTED` cho vai trò chưa tiết lộ.
