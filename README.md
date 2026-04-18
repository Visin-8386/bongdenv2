<div align="center">
  <h1>🏠 Smart Home ESP32 - BongdenV2</h1>
  <p><i>Hệ thống nhà thông minh toàn diện kết hợp IoT (ESP32), Backend (Node.js/PostgreSQL) và App Mobile (Flutter).</i></p>
  
  [![ESP-IDF](https://img.shields.io/badge/ESP--IDF-v5.x-red.svg)](https://docs.espressif.com/projects/esp-idf/en/latest/esp32/)
  [![Flutter](https://img.shields.io/badge/Flutter-v3.x-blue.svg)](https://flutter.dev/)
  [![Node.js](https://img.shields.io/badge/Node.js-EXPRESS-green.svg)](https://nodejs.org/)
  [![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-blue.svg)](https://www.postgresql.org/)
  [![Docker](https://img.shields.io/badge/Docker-Ready-2496ED.svg)](https://www.docker.com/)
</div>

<br>

Dự án **BongdenV2** là một giải pháp nhà thông minh, cho phép giám sát và điều khiển thiết bị (đèn, ổ cắm, v.v...) của bạn thông qua một ứng dụng di động trực quan. Đặc biệt, hệ thống cung cấp công cụ tự động đồng bộ cấu hình IP giúp kết nối trơn tru giữa Firmware ESP32, ứng dụng Flutter và máy chủ Backend nội bộ.

---

## 🚀 Giới thiệu tổng quan

Hệ thống được thiết kế với 3 thành phần chính:
1. **Thiết bị IoT (Firmware ESP32):** Được viết trên nền tảng **ESP-IDF**, xử lý điều khiển phần cứng (Cảm biến/Relay) và giao tiếp mạng.
2. **Backend Server (Node.js & PostgreSQL):** Đóng gói hoàn toàn bằng **Docker Compose**, lưu trữ lịch sử trạng thái thiết bị, quản lý người dùng với JWT / bcrypt.
3. **Ứng dụng Mobile (Flutter):** Giao diện cho phép người dùng điều khiển và theo dõi trạng thái thiết bị theo thời gian thực. Báo cáo thống kê, tích hợp tài khoản hệ thống.

---

## 🛠 Công nghệ sử dụng

* **IoT Firmware:** C / C++ (ESP-IDF framework)
* **Backend:** Node.js, Express.js
* **Cơ sở dữ liệu:** PostgreSQL (kèm Adminer để quản lý DB qua web)
* **Giao diện di động:** Dart (Flutter Framework)
* **Triển khai & Môi trường:** Docker & Docker Compose, Windows Batch Scripts (`.cmd`) / PowerShell.

---

## 📂 Kiến trúc Thư mục

```plaintext
bongdenv2/
├── backend/                  # Mã nguồn server Node.js & Dockerfile
├── db/                       # Khởi tạo schema PostgreSQL (init.sql)
├── figma/                    # File thiết kế giao diện UI/UX
├── main/                     # Mã nguồn Firmware ESP32 (viết bằng C)
├── scripts/                  # Cript PowerShell hỗ trợ sync config
├── smart_home_app-.../       # Mã nguồn Flutter Mobile App
├── .env.example              # Mẫu file thiết lập môi trường hệ thống
├── docker-compose.yml        # Tệp cấu hình Docker chạy Backend & Database cục bộ
├── run_app.cmd               # Script khởi chạy Flutter với IP truyền động
├── sync_config.cmd           # Công cụ tự động đồng bộ IP tự động hóa cho cả ESP32 và Flutter
└── DOCKER_DATABASE.md        # Tài liệu hướng dẫn Database chi tiết
```

---

## ⚙️ Hướng dẫn Cài đặt & Khởi chạy

### 1. Cấu hình Môi trường (Bắt buộc)
Để Firmware thiết bị, App Mobile và Backend có thể nói chuyện được với nhau, IP được dùng chung đóng vai trò vô cùng quan trọng:
1. Copy file `.env.example` thành `.env` ở thư mục gốc của project.
2. Sửa lại giá trị `SERVER_IP` trong `.env` thành IP mạng LAN hiện tại của máy tính bạn:
   ```env
   SERVER_IP=192.168.x.x
   ...
   ```
3. Chạy lệnh đồng bộ để tự động sinh cấu hình mạng cho cả SDK của ESP32 lẫn Flutter:
   ```cmd
   .\sync_config.cmd
   ```

### 2. Khởi chạy Backend & Cơ sở dữ liệu (Docker)
Máy chủ sử dụng Docker giúp đơn giản hóa trong việc cài đặt.
```cmd
# Khởi động dịch vụ hệ thống chạy ngầm
docker compose up -d
```
> **Adminer (Quản lý DB)*: Có thể truy cập tại `http://localhost:8080`. (Cổng server API mặc định là `3000`).

### 3. Nạp Firmware ESP32
Sau bước 1, file `main/runtime_config.h` đã được cập nhật chính xác IP Server.
1. Sử dụng extension **ESP-IDF** (VSCode) hoặc ESP-IDF command line.
2. Build firmware, chọn cổng COM đang cắm ESP32.
3. Flash vào mạch ESP32. 

### 4. Khởi chạy Ứng dụng Mobile Flutter
Khởi chạy script `run_app.cmd` thay cho việc gọi `flutter run` bình thường. Điều này giúp truyền environment variables từ `.env` file vào thẳng môi trường của Dart một cách tự động.

```cmd
# Khởi chạy thiết bị
.\run_app.cmd
# Hoặc khởi chạy debug với web/chrome
.\run_app.cmd -d chrome
```

---

## 📊 Cơ sở dữ liệu Schema

Hệ thống ghi nhận và lưu trữ trạng thái rõ ràng tại CSDL PostgreSQL, bao gồm:
- Bảng `users`, `homes`, `devices` để phân quyền quản lý nhà và từng thiết bị.
- `device_state_history`: Lưu vết lịch sử tắt/bật kèm `timestamp` chính xác để người dùng có thể trích xuất phục vụ báo cáo.
- `telemetry`: Ghi nhận dữ liệu định kỳ của thiết bị báo gửi lến server.

*(Chi tiết có sẵn trong thư mục tài liệu Database `DOCKER_DATABASE.md`)*

---

*Được phát triển với ❤️ cho nền tảng IoT & Nhà thông minh.*
