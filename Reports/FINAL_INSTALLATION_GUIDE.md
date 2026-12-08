# FINAL INSTALLATION GUIDE (ESIGN — IPHONE)
**Artifact Source:** GitHub Actions Run `48119869189` → **`AdsControl-iOS-ARM64-Theos`** (`259,000` bytes)  
**Original IPA:** `C:\Users\ADMIN\Downloads\GAME\Làng Sói-5.40.1196.ipa` (`com.Heallios.WerewolvesVoiceOnline`, `5.40.1196`)

---

## 1. Các bước cài đặt bằng ESign
1. Mở [`https://github.com/CODEMMO-VN/Wolvesville/actions/runs/48119869189`](https://github.com/CODEMMO-VN/Wolvesville/actions/runs/48119869189) trên trình duyệt đã đăng nhập GitHub → tải artifact **`AdsControl-iOS-ARM64-Theos`**.
2. Giải nén lấy **`AdsControl.dylib`** (kiểm tra checksum khớp `Reports/SHA256SUMS_CI.txt` trong file zip).
3. Đưa `Làng Sói-5.40.1196.ipa` và `AdsControl.dylib` vào **ESign** → chọn **Ký (Sign)** → **Thêm thư viện (`AdsControl.dylib`)** → giữ nguyên `MinimumOSVersion >= 10.0` → tiến hành ký và cài đặt lên iPhone.

## 2. Checklist xác minh sau khi cài trên iPhone
1. Mở game → xác nhận vào màn hình Login bình thường, **Chơi ngay / Đăng nhập không bị treo**.
2. Xác nhận **nút nổi logo ninja** xuất hiện đúng vùng Safe Area, kéo thả mượt, không bị che bởi notch/thanh trạng thái.
3. Mở menu → kiểm tra đủ 5 tab (`Dash`, `Set`, `Ads`, `Logs`, `TEST`).
4. Vào tab `Set` → đổi **`DARK / LIGHT`** (kiểm tra toàn bộ 5 tab + launcher đổi màu Đen/Trắng tức thời), thay đổi size/opacity, thoát game mở lại kiểm tra settings được giữ nguyên.
5. Vào tab `Ads` → bật/tắt `Ads Control`, kiểm tra `Actual Status: Unavailable` và thông báo lý do rõ ràng.
6. Vào tab `TEST` → bật/tắt `SHOW ALL PLAYER ROLES`, kiểm tra nhóm `MISC` (`Voice Chat Khi Chet`, `Voice Chat Khi Bi Cam`, `IdxTo`, `Spam Throw Item`), và vào tab `Logs` bấm `Copy Logs` để lưu lại bằng chứng runtime.
