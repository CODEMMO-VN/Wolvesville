# ESIGN DEBUG EVIDENCE (`ESIGN_DEBUG_EVIDENCE.md`)

## 1. Lệnh kiểm tra đã chạy & Output thực tế

### Lệnh 1: Tìm file artifact, `.deb`, `.ipa` trên Windows
```powershell
Get-ChildItem -Path "C:\Users\ADMIN\Downloads", "C:\Users\ADMIN\Downloads\GAME" -Name | Where-Object { $_ -match "AdsControl|igamemod|Lang|Soi|Wolves|ESign|\.ipa$|\.deb$|\.dylib$|\.zip$" }
```
- **Kết quả:** Tìm thấy `C:\Users\ADMIN\Downloads\AdsControl-iOS-ARM64-Theos.zip` và `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa`. **Không tìm thấy** `igamemodv0.4.3.deb` và **không tìm thấy** file IPA đã ký xuất ra từ ESign.

### Lệnh 2: Kiểm tra ZIP, SHA256, Build Log và Mach-O `AdsControl.dylib`
- **File kiểm tra:** `C:\Users\ADMIN\Downloads\AdsControl-iOS-ARM64-Theos.zip`
- **SHA256 thực tế:**
  - `AdsControl.dylib`: `1c780f7117257da4539556b293d2802462448110417f8be58270d809cedaa18b` (`106,208` bytes)
  - `AdsControl.deb`: `d6f8bc2b2fe9a5a3942fe249e904db0a54201e206c64bd318b39d25e835b1e12` (`20,516` bytes)
  - Khớp `Reports/SHA256SUMS_CI.txt`.
- **Mach-O `AdsControl.dylib`:**
  - `magic=0xfeedfacf cputype=0x100000c filetype=6 ncmds=28`
  - `LC_ID_DYLIB: @rpath/AdsControl.dylib`
  - `LC_BUILD_VERSION: platform=2 minos=14.0.0 sdk=16.5.0`
  - `LC_LOAD_DYLIB`: `libobjc.A.dylib`, `Foundation`, `CoreFoundation`, `UIKit`, `QuartzCore`, `CoreGraphics`, `Network`, `libc++.1.dylib`, `libSystem.B.dylib`
  - `LC_CODE_SIGNATURE: present`

### Lệnh 3: Kiểm tra Mach-O `LngSi` (IPA gốc)
- **File kiểm tra:** `langsoi_extracted\Payload\LngSi.app\LngSi`
- **Kết quả:** `magic=0xfeedfacf cputype=0x100000c filetype=2 ncmds=106`
- `LC_RPATH`: `/usr/lib/swift`, `@executable_path/Frameworks`, `@loader_path/Frameworks`

### Lệnh 4: Kiểm tra source `AdsControlLifecycle.m` & `AdsControlEntry.mm`
- `AdsControlEntry.mm:3-8`: `__attribute__((constructor))` gọi `startIfTargetApplication`.
- `AdsControlLifecycle.m:9, 47-50`: So sánh cứng `![bundleId isEqualToString:@"com.Heallios.WerewolvesVoiceOnline"]`.
- `AdsControlLifecycle.m:53-61`: Chỉ lắng nghe `UIApplicationDidBecomeActiveNotification` và `UIDeviceOrientationDidChangeNotification` (thiếu `UIWindowDidBecomeKeyNotification` và `dispatch_after`).
- `AdsControlLifecycle.m:69`: Bỏ qua scene nếu `activationState != UISceneActivationStateForegroundActive`.

## 2. Những bước chưa thực hiện được (`BLOCKED` / `UNKNOWN`)
- Kiểm tra `LC_LOAD_DYLIB` và `Info.plist` trên IPA đầu ra từ ESign (chưa có file `.ipa` đã ký).
- Kiểm tra cấu trúc `igamemodv0.4.3.deb` (file không tồn tại trên máy).
- Đọc runtime console / crash log / `dyld` log trên iPhone thật (không có macOS/Xcode/thiết bị kết nối).
