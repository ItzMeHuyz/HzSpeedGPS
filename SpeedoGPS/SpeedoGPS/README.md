# Speedo GPS – đồng hồ tốc độ GPS cho iPhone (iOS 15+)

SwiftUI thuần, không thư viện ngoài, target iOS 15.0 (chạy được trên iPhone 6s Plus – iOS 15.8.x).

## Cách tạo file .IPA (không cần Mac)
1. Tạo repo GitHub (private cũng được), upload TOÀN BỘ thư mục này (nhớ cả thư mục ẩn `.github`).
2. Vào tab **Actions** → **Build IPA** → **Run workflow** (hoặc tự chạy sau khi push).
3. Chờ ~5 phút, mở lần chạy → mục **Artifacts** → tải `SpeedoGPS-ipa` → giải nén ra `SpeedoGPS.ipa`.
4. File IPA này chưa ký. Cài lên máy bằng **Sideloadly** (Windows/Mac) hoặc **AltStore** với Apple ID miễn phí
   (hết hạn sau 7 ngày, cài lại là xong), hoặc TrollStore nếu máy hỗ trợ.

## Nếu có Mac
`brew install xcodegen && xcodegen generate && open SpeedoGPS.xcodeproj` → chọn máy → Run.

## Tính năng
- Tốc độ km/h cỡ lớn ở giữa, font Digital-7; MAX / AVG / giờ / ODO / TRIP bên dưới.
- 5 theme: Đen-Xanh lá (mặc định), Vàng-Đen, Đen-Xanh dương, Đen-Đỏ (Cyberpunk), Trắng-Đen.
- Bản đồ + nút chấm đỏ để ghi hành trình (như Strava); xem lại trong Cài đặt, xuất file .GPX.
- Cài đặt (icon bánh răng): theme, giữ màn hình sáng, đồng hồ 24h, nguồn bản đồ Apple/Google, font số, reset trip/odo.
- Chạy nền khi khoá màn hình (thanh xanh vị trí).
- Muốn nền Cyberpunk bằng ảnh riêng: thêm ảnh tên `cyber_bg` vào `Resources/Assets.xcassets`.
