# Demo Sensors - Bài tập Chương 20

Ứng dụng Flutter minh họa cách sử dụng các cảm biến trên thiết bị di động.

## 🎯 Mục tiêu

Xây dựng 3 ứng dụng thực tế sử dụng cảm biến:
1. **Motion Tracker** - Đếm số lần lắc điện thoại
2. **Explorer Tool** - GPS + La bàn định hướng  
3. **Light Meter** - Đo cường độ ánh sáng

## 📦 Dependencies

```yaml
sensors_plus: ^6.1.0      # Accelerometer, Gyroscope, Magnetometer
geolocator: ^13.0.2       # GPS/Location
light_sensor: ^3.0.1      # Light sensor
permission_handler: ^11.3.1 # Quản lý quyền
```

## ⚙️ Cài đặt

### 1. Clone hoặc mở dự án

```bash
cd demo_sensors
flutter pub get
```

### 2. Cấu hình quyền

#### Android
File `android/app/src/main/AndroidManifest.xml` đã được cấu hình:
- `ACCESS_FINE_LOCATION` - GPS chính xác
- `ACCESS_COARSE_LOCATION` - Vị trí tương đối
- `ACTIVITY_RECOGNITION` - Nhận diện hoạt động

#### iOS  
File `ios/Runner/Info.plist` đã được cấu hình:
- `NSLocationWhenInUseUsageDescription` - Quyền vị trí
- `NSMotionUsageDescription` - Quyền cảm biến chuyển động

### 3. Chạy ứng dụng

**⚠️ QUAN TRỌNG: Phải sử dụng thiết bị thật!**

Emulator/Simulator không hỗ trợ đầy đủ cảm biến.

#### Kết nối điện thoại Android:
```bash
# Kiểm tra thiết bị
flutter devices

# Chạy app
flutter run
```

#### Kết nối iPhone:
```bash
# Kiểm tra thiết bị
flutter devices

# Chạy app (cần cấu hình signing trong Xcode)
flutter run
```

## 📱 Hướng dẫn sử dụng

### 1. Motion Tracker (Đo chuyển động)

**Cách test:**
1. Mở chức năng "Motion Tracker"
2. Lắc điện thoại hoặc nhảy tại chỗ
3. Quan sát số đếm tăng lên
4. Màu nền sẽ thay đổi ngẫu nhiên mỗi lần phát hiện lắc

**Yêu cầu báo cáo:**
- Chụp màn hình khi SHAKE COUNT > 10
- Chụp ảnh bạn đang thực hiện động tác lắc/nhảy

### 2. Explorer Tool (GPS + La bàn)

**Cách test:**
1. **Bước ra ngoài trời** (sân trường, công viên...)
2. Mở chức năng "Explorer Tool"
3. Cho phép quyền vị trí khi được hỏi
4. Đợi GPS định vị (có thể mất 10-30 giây)
5. Xoay điện thoại theo các hướng để xem la bàn

**Yêu cầu báo cáo:**
- Chụp màn hình hiển thị tọa độ GPS và la bàn
- Chụp ảnh check-in tại vị trí đó để chứng minh ở ngoài trời

### 3. Light Meter (Đo ánh sáng)

**Cách test:**
1. Mở chức năng "Light Meter"
2. **Test trong tối:** Tắt đèn hoặc che cảm biến bằng tay
3. **Test ngoài sáng:** Bật đèn hoặc ra ngoài trời

**Cảm biến ánh sáng thường ở:**
- Mép trên màn hình (gần camera selfie)
- Một số máy có thể không có cảm biến riêng

**Yêu cầu báo cáo:**
- Chụp màn hình khi LUX thấp (< 50)
- Chụp màn hình khi LUX cao (> 500)
- Chụp ảnh nguồn sáng tương ứng

## 🔬 Nguyên lý hoạt động

### Accelerometer (Gia tốc kế)
- Đo gia tốc theo 3 trục X, Y, Z
- Công thức tính tổng: `√(x² + y² + z²)`
- Ngưỡng phát hiện lắc: 15 m/s²
- Debounce 500ms để tránh đếm trùng

### Magnetometer (Từ kế)  
- Đo từ trường Trái đất
- Tính góc: `atan2(y, x)` 
- Chuyển radian sang độ: `angle * 180 / π`
- Hiển thị 8 hướng chính: N, NE, E, SE, S, SW, W, NW

### GPS (Geolocator)
- Sử dụng `LocationAccuracy.high` cho độ chính xác cao
- Cần bật GPS trên thiết bị
- Hoạt động tốt nhất ngoài trời

### Light Sensor
- Đo cường độ ánh sáng (đơn vị Lux)
- Thang đo: 0-10000+ Lux
- Theme tự động đổi theo môi trường

## 🐛 Xử lý lỗi thường gặp

### "Thiết bị không có cảm biến"
- Một số điện thoại giá rẻ không có đủ cảm biến
- Thử trên thiết bị khác

### GPS không hoạt động
- Kiểm tra đã bật GPS/Location trên điện thoại
- Ra ngoài trời (không test trong nhà)
- Đợi 30 giây cho GPS định vị

### La bàn không chính xác
- Tránh xa kim loại, nam châm
- Làm chuẩn la bàn: Xoay điện thoại theo hình số 8 trong không trung

### "Quyền bị từ chối"
- Vào Settings → Apps → Demo Sensors
- Cấp quyền Location, Motion

## 📝 Nộp bài

Báo cáo PDF/Word gồm:

1. **Link GitHub** chứa mã nguồn
2. **Ảnh minh chứng:**
   - Trang 1: Motion Tracker (màn hình + ảnh thực hiện động tác)
   - Trang 2: Explorer Tool (màn hình GPS + ảnh check-in ngoài trời)
   - Trang 3: Light Meter (2 ảnh: tối & sáng + nguồn sáng)

## 📚 Tài liệu tham khảo

- [sensors_plus documentation](https://pub.dev/packages/sensors_plus)
- [geolocator documentation](https://pub.dev/packages/geolocator)
- [light_sensor documentation](https://pub.dev/packages/light_sensor)

## 🎓 Ghi chú

> Những lập trình viên Mobile giỏi là những người hiểu rõ phần cứng họ đang điều khiển. Hãy bước ra ngoài và kiểm chứng code của chính mình!

---
**Chúc bạn làm bài tốt! 🚀**
