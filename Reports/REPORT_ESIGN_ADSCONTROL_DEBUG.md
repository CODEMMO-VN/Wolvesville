# REPORT — ESIGN & ADS CONTROL DEBUG (`REPORT_ESIGN_ADSCONTROL_DEBUG.md`)

## 1. Tổng quan hiện trạng
- **Ứng dụng:** Làng Sói (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`)
- **Hiện tượng:** Ký `Làng Sói-5.40.1196.ipa` kèm `AdsControl.dylib` bằng ESign thành công, cài đặt và mở đến màn hình Login bình thường, nhưng không thấy nút nổi Ads Control.
- **Skills đã đọc & áp dụng:**
  - `C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\systematic-debugging\SKILL.md`
  - `C:\Users\ADMIN\.gemini\antigravity\scratch\.agents\skills\mobile-design\platform-ios.md`

## 2. Cấu trúc artifact thực tế (`AdsControl-iOS-ARM64-Theos.zip`)
- **File trên đĩa:** `C:\Users\ADMIN\Downloads\AdsControl-iOS-ARM64-Theos.zip`
- **Thành phần bên trong (`VERIFIED`):**
  - `AdsControl.dylib` (`106,208` bytes)
  - `AdsControl.deb` (`20,516` bytes)
  - `Reports/SHA256SUMS_CI.txt` (`168` bytes)
  - `Logs/build_ubuntu_theos.log` (`1,220` bytes)
  - `Logs/install_theos.log` (`1,009,634` bytes)
  - `Logs/windows_preflight.log`, `Logs/windows_preflight_matrix.log`

## 3. Kết quả xác minh `AdsControl.dylib` (`VERIFIED`)
- **Mach-O Header:** `magic=0xfeedfacf`, `cputype=0x100000c` (ARM64), `filetype=6` (`MH_DYLIB`), `minos=14.0.0`, `sdk=16.5.0`, `LC_CODE_SIGNATURE` present.
- **Install Name (`LC_ID_DYLIB`):** `@rpath/AdsControl.dylib`.
- **Dependencies (`LC_LOAD_DYLIB`):** Chỉ link 9 thư viện hệ thống Apple (`libobjc.A.dylib`, `Foundation`, `CoreFoundation`, `UIKit`, `QuartzCore`, `CoreGraphics`, `Network`, `libc++.1.dylib`, `libSystem.B.dylib`). **Không** phụ thuộc `CydiaSubstrate`.
- **Checksum:** `1c780f7117257da4539556b293d2802462448110417f8be58270d809cedaa18b` — khớp chính xác `Reports/SHA256SUMS_CI.txt`.
- **Kết luận phần artifact:** `AdsControl.dylib` là Mach-O ARM64 hợp lệ, không bị lỗi thiếu `CydiaSubstrate` hay sai kiến trúc.

## 4. Kết quả kiểm tra IPA đầu vào và đầu ra
- **IPA đầu vào (`C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa`):** `VERIFIED` nguyên vẹn (`SHA256: 1ABDB6CC1B731F14A061C6957744144340572792B4C99EC3CFAAF104CA517CBA`).
- **Mach-O `LngSi`:** `cputype=0x100000c` (ARM64), có `LC_RPATH: @executable_path/Frameworks` và `LC_RPATH: @loader_path/Frameworks` (tương thích `@rpath/AdsControl.dylib` nếu đặt trong `Frameworks/`).
- **IPA đầu ra đã ký bởi ESign:** **KHÔNG TÌM THẤY** trên máy Windows (`UNKNOWN` — không có file `.ipa` đã ký trong `Downloads/`, `Desktop/`, `Documents/` để kiểm tra `LC_LOAD_DYLIB` và `Info.plist` sau khi ký).

## 5. Kết quả đối chiếu cấu hình ESign (`UNKNOWN`)
- Không có log ESign, provisioning profile hoặc IPA sau khi ký trên máy Windows, nên **không thể xác minh** ESign đã chèn `LC_LOAD_DYLIB` thành công hay đã thay đổi `CFBundleIdentifier` khi ký hay chưa.
- **Phân biệt định dạng gói (`VERIFIED`):**
  - `.ipa`: gói ứng dụng iOS (`Payload/*.app`).
  - `.dylib`: thư viện động Mach-O để ESign chèn vào `Frameworks/` + thêm `LC_LOAD_DYLIB`.
  - `.deb`: gói cài đặt cho trình quản lý gói jailbreak (Sileo/Zebra), chứa cấu trúc `DEBIAN/control` + đường dẫn cài đặt, không tương đương trực tiếp với `.dylib` trong quy trình jailed ESign.

## 6. Kiểm tra source UI (Xác định Source of Truth)
- **Source of Truth đang biên dịch vào `AdsControl.dylib`:** `ADS_CONTROL_OUTPUT/Source/` (Objective-C / Objective-C++ UIKit — 17 file). Các file Unity C# (`AdsOverlayTheme.cs`, `AdsModMenuPanelView.cs`, `AdsModOverlayPresenter.cs`) chỉ là thiết kế tham khảo ở chat trước, **không** nằm trong `AdsControl.dylib`.
- **Điều kiện hiển thị Launcher trong `Source/`:**
  - `AdsControlEntry.mm:3-8` gọi `[[AdsControlLifecycle sharedInstance] startIfTargetApplication]` trong `__attribute__((constructor))`.
  - `AdsControlLifecycle.m:45-61` kiểm tra `bundleIdentifier == @"com.Heallios.WerewolvesVoiceOnline"` và chỉ đăng ký `UIApplicationDidBecomeActiveNotification`.
  - Không phụ thuộc trạng thái Login hay scene Unity cụ thể, nhưng phụ thuộc trực tiếp vào `findActiveKeyWindow` và thời điểm `UIApplicationDidBecomeActiveNotification`.

## 7. Các nguyên nhân đã xác minh trong Source (`VERIFIED` / `FAILED`)
1. **`FAILED` — Kiểm tra cứng `CFBundleIdentifier` (`AdsControlLifecycle.m:9, 47-50`):**
   - Nếu khi ký bằng ESign người dùng hoặc provisioning profile đổi `CFBundleIdentifier` khác `com.Heallios.WerewolvesVoiceOnline`, hàm `startIfTargetApplication` thoát ngay ở dòng 49 và **không bao giờ khởi tạo UI**.
2. **`FAILED` — Thiếu `UIWindowDidBecomeKeyNotification` & Retry sau launch (`AdsControlLifecycle.m:53-61, 67-86`):**
   - `AdsControlDylibInit` chạy trước `UIApplicationMain`. `UIApplicationDidBecomeActiveNotification` có thể phát ra khi Unity chưa tạo xong `UIWindow` hoặc khi `scene.activationState` chưa là `ForegroundActive` (`findActiveKeyWindow` trả `nil` ở dòng 69/79).
   - Vì code không lắng nghe `UIWindowDidBecomeKeyNotification` và không có `dispatch_after` kiểm tra lại sau 1–2 giây, khi game vào màn hình Login, `ensureOverlayAttached` không được gọi lại.

## 8. Các giả thuyết chưa xác minh (`UNKNOWN`)
1. ESign trên iPhone có thực sự chèn `LC_LOAD_DYLIB` cho `AdsControl.dylib` vào `LngSi` hay chỉ đóng gói file mà không inject load command.
2. `CFBundleIdentifier` thực tế của IPA sau khi ký bằng ESign là gì.

## 9. Các dữ liệu còn thiếu (`UNKNOWN`)
- File IPA đã ký xuất ra từ ESign.
- Log/cấu hình ký trong ESign (Certificate / Provisioning Profile / Bundle ID sử dụng).
- File tham khảo `igamemodv0.4.3.deb` (không có trên ổ đĩa Windows).

## 10. Giới hạn kiểm thử do không có macOS (`BLOCKED`)
- Không có Xcode / iOS Simulator / thiết bị iPhone kết nối trực tiếp để chạy `dyld` / `lldb` / Console log kiểm tra `AdsControlDylibInit` có được nạp lúc khởi động hay không.

## 11. Kết luận cuối cùng
- **Artifact `AdsControl.dylib` hợp lệ (`VERIFIED`)**: Đúng Mach-O ARM64, không dính `CydiaSubstrate`, khớp SHA256 CI.
- **Lỗi xác minh chắc chắn nằm ở logic khởi tạo trong `Source/AdsControlLifecycle.m` (`FAILED`):**
  1. Thoát im lặng nếu ESign đổi `CFBundleIdentifier` khỏi `com.Heallios.WerewolvesVoiceOnline`.
  2. Chỉ bám `UIApplicationDidBecomeActiveNotification` mà bỏ qua `UIWindowDidBecomeKeyNotification` và `ForegroundInactive`, khiến `ensureOverlayAttached` có thể bị trượt qua lúc Unity tạo `UIWindow` cho màn hình Login.
- **Chưa thể loại trừ (`UNKNOWN`):** Liệu ESign có thực sự thêm `LC_LOAD_DYLIB` vào `LngSi` hay chưa (vì không có IPA đầu ra để kiểm tra).

## 12. Các bước kiểm tra tiếp theo an toàn và có thể tái hiện
1. Export file `.ipa` đã ký từ ESign sang Windows để kiểm tra `Info.plist` (`CFBundleIdentifier`) và `LngSi` (`LC_LOAD_DYLIB`).
2. Nếu muốn sửa lỗi logic khởi tạo trong `Source/AdsControlLifecycle.m`:
   - Bỏ chặn cứng `CFBundleIdentifier` (hoặc cho phép prefix/wildcard hợp lệ của app đang chạy) vì `AdsControl.dylib` được inject trực tiếp vào bundle ứng dụng mục tiêu.
   - Đăng ký thêm `UIWindowDidBecomeKeyNotification`, chấp nhận cả `UISceneActivationStateForegroundInactive` khi tìm `UIWindow`, và thêm `dispatch_after` (`1.0s` / `2.5s`) gọi `ensureOverlayAttached` để đảm bảo gắn vào `UIWindow` của Unity khi vào màn hình Login.
   - Rebuild trên GitHub Actions (`ubuntu-22.04` Theos) và thử lại.
