# Progress - Flutter UI to ESP32 Light Control Integration

Cập nhật: 2026-04-04

## 1) Mục tiêu hiện tại
- Giữ nguyên UI đã dựng theo mock.
- Code tiếp phần xử lý để app Flutter điều khiển đèn thật trên ESP32.
- Đồng bộ trạng thái đèn giữa:
  - Công tắc vật lý trên thiết bị.
  - App Flutter (Home, Control Device).

## 2) Hiện trạng firmware ESP32 (đang có)
- Project ESP-IDF hiện expose HTTP API:
  - `GET /state` -> trả về `{"on": true|false}`
  - `GET /light?on=1|0` -> bật/tắt relay và trả state mới
- Có công tắc cứng trên GPIO, khi gạt công tắc thì relay đổi trạng thái.
- App cần polling để bắt trạng thái thay đổi từ công tắc cứng.

## 3) Tham chiếu logic xử lý từ thư mục figma
- File tham chiếu: `figma/App.tsx`
- Luồng chính đang làm đúng cho case bật/tắt đèn:
  - Hàm gửi lệnh: gọi `/light?on=...`
  - Hàm đồng bộ: gọi `/state`
  - Polling mỗi 2 giây để bắt thay đổi từ công tắc vật lý.
  - Có timeout request + chống gửi lệnh chồng nhau.

## 4) Checklist tiến độ theo từng màn (image3 -> image14)

| Image | Màn hình | File Flutter | UI | Logic/Integration | Ghi chú |
|---|---|---|---|---|---|
| image3 | Splash | `lib/features/onboarding/screens/splash_screen.dart` | DONE | TODO | Chỉ animation/chuyển màn |
| image4 | Sign In | `lib/features/auth/screens/sign_in_screen.dart` | DONE | TODO | Chưa nối auth backend |
| image5 | Home (empty/all devices) | `lib/features/home/screens/home_screen.dart` | DONE | TODO | Toggle hiện đang local, chưa gọi ESP32 |
| image6 | Add Device | `lib/features/devices/screens/add_device_screen.dart` | DONE | TODO | Đang mô phỏng scan/timer |
| image7 | Scan Device | `lib/features/devices/screens/scan_device_screen.dart` | DONE | TODO | Đang mock scan success |
| image8 | Enter Setup Code | `lib/features/devices/screens/enter_setup_code_screen.dart` | DONE | TODO | Đang mock delay 2s |
| image9 | Device Connect (progress) | `lib/features/devices/screens/device_connect_screen.dart` | DONE | TODO | Đang fake progress + add local device |
| image10 | Device Success | `lib/features/devices/screens/device_success_screen.dart` | DONE | TODO | Chưa verify thiết bị thật |
| image11 | Home (full devices) | `lib/features/home/screens/home_screen.dart` | DONE | TODO | Data giả từ repository |
| image12 | Category Detail | `lib/features/devices/screens/category_detail_screen.dart` | DONE | TODO | Lọc local list |
| image13 | Control Device | `lib/features/devices/screens/control_device_screen.dart` | DONE | TODO | Switch chỉ đổi state local |
| image14 | Smart Automation | `lib/features/smart/screens/smart_screens.dart` | DONE | TODO | Scene/automation đang static/mock |

## 5) Đánh giá nhanh phần data hiện tại
- `lib/core/repositories/device_repository.dart` đang là dữ liệu mẫu (dummy).
- Tất cả bật/tắt hiện mới cập nhật local state (`ValueNotifier`) chứ chưa chạm HTTP API ESP32.
- Chưa có tầng service riêng cho network ESP32.

## 6) Kế hoạch triển khai xử lý (ưu tiên theo mục tiêu bật/tắt đèn)

### P0 - Kết nối đèn thật (bắt buộc)
- [ ] Tạo service giao tiếp ESP32: `lib/core/services/esp32_light_api.dart`
  - [ ] `Future<bool?> getLightState()` gọi `GET /state`
  - [ ] `Future<bool> setLightState(bool on)` gọi `GET /light?on=...`
  - [ ] timeout + parse lỗi rõ ràng
- [ ] Tạo cấu hình IP thiết bị trong app:
  - [ ] tạm hard-code 1 IP trong config để chạy demo nhanh
  - [ ] sau đó chuyển sang lưu settings (SharedPreferences)
- [ ] Nối Home toggle vào API thật:
  - [ ] đổi hành vi từ `toggleDevice()` local sang gọi `setLightState()`
  - [ ] chỉ apply UI state khi request thành công
- [ ] Nối Control Device switch vào API thật tương tự Home.
- [ ] Polling trạng thái `/state` mỗi 2 giây cho đèn chính:
  - [ ] nếu công tắc cứng đổi trạng thái -> cập nhật UI ngay

### P1 - Ổn định và UX
- [ ] Hiển thị trạng thái gửi lệnh (loading/disabled) khi đang request.
- [ ] Chống race-condition khi bấm toggle liên tục.
- [ ] Thông báo lỗi kết nối (SnackBar/banner) khi ESP32 offline.

### P2 - Device onboarding thật
- [ ] Thay mock flow Add/Scan/Connect bằng flow thật theo provisioning.
- [ ] Lưu metadata thiết bị thật (id, ip, room, type) thay vì dummy.

### P3 - Smart/Automation
- [ ] Chuyển scene từ static list sang dữ liệu backend.
- [ ] Mapping scene action -> gọi API thiết bị tương ứng.

## 7) Definition of Done cho milestone "Bật/tắt đèn từ Flutter"
- [ ] Từ Home bật/tắt được relay thật.
- [ ] Từ Control Device bật/tắt được relay thật.
- [ ] Gạt công tắc cứng trên thiết bị, app đổi trạng thái trong <= 2-3 giây.
- [ ] Khi ESP32 mất mạng, app không crash và có thông báo lỗi rõ.

## 8) Gợi ý thứ tự code ngay bây giờ
1. Tạo `esp32_light_api.dart` + model response đơn giản.
2. Sửa `device_repository.dart` để có hàm async `syncLightState()` và `setLightState()`.
3. Nối vào `home_screen.dart` và `control_device_screen.dart`.
4. Thêm timer polling trong lifecycle màn Home (và dừng khi dispose).
5. Test thực tế với ESP32 đang chạy hiện tại.
