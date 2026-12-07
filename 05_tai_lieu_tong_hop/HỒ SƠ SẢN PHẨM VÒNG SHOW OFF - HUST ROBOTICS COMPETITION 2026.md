*HUST ROBOTICS COMPETITION 2026*

# **HỒ SƠ SẢN PHẨM VÒNG SHOW OFF**

*Mẫu báo cáo của đội thi gửi Ban Giám khảo trước buổi Show-off. Điền trực tiếp vào các phần trong ngoặc vuông; có thể thêm dòng, mở rộng phần trả lời và chèn ảnh. Không cần thiết kế lại tài liệu.*

# **1\. Thông tin chung**

## ***1.1. Tên đội và mã đội***

newBt4pc0de

## ***1.2. Bảng dự thi***

Sinh viên

## ***1.3. Đội trưởng và liên hệ***

\[Họ tên / email / số điện thoại liên hệ\]

## ***1.4. Tóm tắt sản phẩm***

Robot dò line của đội sử dụng vi điều khiển **STM32F103C8T6 (Blue Pill, 72 MHz, 128 KiB Flash thực tế, 20 KB RAM)**, cấp nguồn bằng **pin LiPo 2S 7.4V** (8.4V sạc đầy) kết hợp mạch hạ áp **Buck 3.3V** cho khối logic. Hệ thống cảm biến và ngoại vi gồm cụm cảm biến hồng ngoại 9 chân **BFD-1000**, cảm biến đo khoảng cách laser **VL53L1X (TOF400C)** và **01 màn hình OLED nhỏ vuông I2C** (dùng chung bus phần cứng `I2C2 PB10/PB11` ở `400 kHz`), mạch công suất **TB6612FNG** và hai động cơ DC giảm tốc 6V 500 RPM tích hợp encoder vuông góc.

**Phân tách rõ trạng thái đã kiểm chứng thực tế vs giả lập:**
- **Đã kiểm chứng trên phần cứng / toolchain thực tế:** Biên dịch `0 lỗi / 0 cảnh báo` trên cả 3 môi trường PlatformIO (`bluepill_f103c8`, `test_line`, `bluepill_swd_test`), cấu hình thanh ghi phần cứng `TIM4` PWM `20 kHz`, `TIM2`/`TIM3` Encoder `x4`, và đã quét thông mạch 20/20 chân GPIO qua ST-LINK/V2 ở cấu hình ban đầu *(sau khi chuyển `S4/S5` sang `PA4/PA5` và mở `I2C2 PB10/PB11`, đội sẽ chạy lại `test pins` 22 chân + `i2c scan` khi gắn đủ VL53L1X và OLED)*.
- **Đã kiểm chứng qua giả lập HIL & Unit Test trên host:** Vượt qua 9/9 kịch bản HIL tích hợp (`sim run all`) và bộ kiểm thử biên cho toàn bộ các cải tiến: đo quãng đường bằng encoder (`mm`) cho vượt đoạn đứt `50–70 mm` và nhận diện vùng đích `300 × 300 mm` (hỗ trợ cả ô đen kín lẫn ô khung viền), chống báo nhầm đảo màu ở góc nhọn `60–80°`, khâu D cửa sổ trượt `4 mẫu (20 ms)`, đo vận tốc RPM trên cửa sổ `20 ms`, và khung phát hiện/né vật cản VL53L1X.
- **Các hạng mục đang tiếp tục hoàn thiện trên sân bạt PVC thật:** Đo kích thước/khối lượng tổng thể sau lắp ráp cuối, kiểm tra cực tính BFD-1000 và chiều trộn hai bánh trên khung thật, đo `enc cpr` / đường kính bánh thật, tinh chỉnh `Kp`/`Kd` trên bạt PVC thật và kiểm nghiệm thực tế quỹ đạo né vật cản `OBS_AVOID`.

## ***1.5. Thành viên và tiến độ thực hiện***

*Ghi đúng phần việc thực tế của từng thành viên.*

| Họ tên | Trường và mã SV | Phần việc và kết quả đã thực hiện |
| :---- | :---- | :---- |
| \[Thành viên 1\] | \[Trường / mã SV\] | \[Vai trò; sản phẩm đã hoàn thành\] |
| \[Thành viên 2\] | \[...\] | \[...\] |
| \[Thành viên 3\] | Đại học Bách Khoa Hà Nội /202414321 | \[...\] |
| \[Thành viên 4\] | \[...\] | \[...\] |
| \[Thành viên 5\] | \[...\] | \[...\] |

## ***1.6. Khó khăn chính cần trao đổi với BGK***

1. **Quỹ đạo vòng né vật cản (`Ø20×50 mm` hoặc hộp `20×20×50 mm`) trong mốc mất line 3 giây và hành lang 300 mm:** Đội đã tích hợp thêm cảm biến đo khoảng cách laser **VL53L1X (TOF400C)** trên `I2C2` (đo chính xác theo `mm`, không phụ thuộc độ phản xạ hồng ngoại như `NEAR`) và xây dựng sẵn chế độ dừng an toàn (`obs avoid 0`) lẫn khung vòng né dẫn đường bằng encoder 3 pha (`obs avoid 1`). Tuy nhiên, vì thể lệ chỉ đảm bảo ít nhất 1 trong 2 bên vật cản đủ chỗ vòng qua và có vật nhỏ trừ điểm cách đường `300 mm`, đội muốn trao đổi với BGK về phương án xác định phía trống hiệu quả khi chỉ dùng 1 cảm biến VL53L1X phía trước (ví dụ quét góc đầu xe trước khi đánh lái hay bố trí thêm cảm biến phụ bên hông).
2. **Cân bằng giữa khoảng sáng gầm thanh BFD-1000 (`>= 8–10 mm`) với gờ giảm tốc cao `6 mm` và góc nhọn `60–80°`:** Do gờ giảm tốc trên sân có chiều cao `6 mm` (`100 × 18 × 6 mm`), thanh cảm biến BFD-1000 không thể đặt sát sàn mà phải duy trì **khoảng sáng gầm `>= 8–10 mm`** để không bị vướng/cạ gờ. Ở khoảng cách này, cảm biến TCRT5000 nhạy hơn với ánh sáng môi trường và dễ rung ngắn khi xe qua 3 gờ liên tiếp cách nhau `100 mm`. Đội đã chuyển trạng thái giữ hướng vượt đứt nét `STATE_GAP_HOLD` sang đo theo quãng đường encoder (`85 mm`) và làm mượt khâu D bằng cửa sổ trượt `20 ms`, đồng thời cần kiểm chứng trực tiếp độ ổn định ngưỡng cắt biến trở trên bạt PVC của BTC.
3. **Quy cách ô đích `300 × 300 mm` trên sa bàn chính thức:** Firmware hiện đã hỗ trợ chọn cấu hình (`finish mode solid|border|auto`) và canh quãng tiến bằng encoder (`finish_enter_mm = 220 mm`) để cả hình chiếu robot nằm gọn trong ô `300 × 300 mm` cho cả trường hợp ô đích đen kín lẫn ô khung viền. Đội muốn xác nhận thêm quy cách chính thức của ô đích và sự xuất hiện của ngã ba chữ T (T-junction) khi công bố sa bàn vòng loại để chọn cố định chế độ `solid` hoặc `border` phù hợp nhất.

# **2\. Cấu hình và thiết kế robot**

*Thông số dưới đây là thông số của robot thực tế khi lắp đầy đủ pin và bộ phận thi đấu. Tự đo và ghi kết quả; chưa đo thì ghi "Chưa đo".*

| Thông số | Kết quả của đội |
| :---- | :---- |
| Dài × rộng × cao | Chưa đo *(thiết kế trong giới hạn ≤ 250 × 250 mm)* |
| Khối lượng gồm pin | Chưa đo *(dưới 5 kg theo thể lệ)* |
| Pin và điện áp danh định trên nhãn | **Pin LiPo 2S — 7.4V danh định** (8.4V khi sạc đầy); \[điền dung lượng ... mAh thực tế trên nhãn\] *(đạt chuẩn điện áp trên nhãn ≤ 12 V)* |
| Kích thước và vị trí cảm biến | Cụm BFD-1000 (`S1..S5`, `SLP`, `NEAR`) đặt phía trước trục bánh chủ động, **thiết kế khoảng sáng gầm mục tiêu `>= 8–10 mm`** để vượt gờ giảm tốc `6 mm` an toàn *(đo thực tế sau lắp hoàn thiện: Chưa đo)*; cảm biến **VL53L1X (TOF400C)** gắn hướng thẳng về phía trước đầu xe (cao tâm ~25–30 mm để bắt đúng trụ/hộp cao `50 mm`); **OLED vuông I2C** gắn mặt trên khung xe để xem trạng thái trực tiếp |
| Công tắc nguồn và nút chạy | 01 công tắc gạt nguồn tổng cắt cực `(+)` pin LiPo 2S; 01 nút nhấn Start/Stop nối chân `PA2` (kéo xuống `GND`, bật `INPUT_PULLUP`) chuyển giữa `IDLE` và `RUN`; 01 nút Reset cứng trên board STM32 |

## ***2.1. Danh mục phần cứng***

| Bộ phận | Mã hoặc thông số và số lượng | Link sản phẩm (nếu đặt sẵn), tự thiết kế ghi chú tự thiết kế |
| :---- | :---- | :---- |
| Khung và bánh xe | Khung xe 2 bánh chủ động (đường kính bánh mặc định cấu hình `44 mm`, đo chuẩn lại trên xe thật) + bánh tự do; số lượng: 01 bộ | \[Link sản phẩm / Tự thiết kế\] |
| Động cơ và mạch công suất | 02 động cơ DC giảm tốc 6V 500 RPM tích hợp encoder vuông góc (kênh C1/C2); 01 module driver cầu H kép TB6612FNG | \[Link sản phẩm\] |
| Vi điều khiển | 01 board STM32F103C8T6 Blue Pill (ARM Cortex-M3 72 MHz, 20 KB RAM, 128 KiB Flash vật lý) | \[Link sản phẩm\] |
| Cảm biến & hiển thị debug | 01 module dò line 9 chân **BFD-1000** (5 cặp IR TCRT5000 + `SLP` + `NEAR`); 01 cảm biến khoảng cách laser **VL53L1X (TOF400C, I2C `0x29`)**; 01 màn hình **OLED vuông I2C** (`0.96"`/`1.3"`, SSD1306/SH1106 `0x3C`) | \[Link sản phẩm\] |
| Nguồn và bộ chuyển đổi | 01 pin **LiPo 2S 7.4V** (8.4V sạc đầy); 01 mạch hạ áp **Buck 3.3V** cấp nguồn logic 3.3V cho toàn bộ mạch điều khiển & cảm biến; 01 công tắc gạt nguồn + 01 nút nhấn | \[Link sản phẩm\] |

## ***2.2. Sơ đồ đấu nối***

![Sơ đồ đấu nối STM32F103C8T6 Blue Pill](./so_do_dau_noi_bluepill.png)

### **a) Sơ đồ khối nguồn (nối chung GND toàn mạch)**

```text
[PIN LIPO 2S 7.4V (8.4V sạc đầy)]
   | (+) ---> [Công tắc nguồn tổng] -+---> Buck 3.3V [IN+]
   |                                 +---> TB6612FNG [VM]
   | (-) ----------------------------+---> Buck 3.3V [IN-]
                                     +---> TB6612FNG [GND]
                                     +---> STM32 Blue Pill [G / GND]
                                     +---> BFD-1000, VL53L1X, OLED & Encoder [GND]

[MẠCH BUCK 3.3V] (Bắt buộc đo đúng 3.3V trước khi cắm vào mạch!)
   OUT+ (3.3V) ---> STM32 Blue Pill [3.3]
               ---> TB6612FNG [VCC]
               ---> Cảm biến BFD-1000 [VCC]   (giữ mức logic 3.3V an toàn cho PA4, PA5, PB1)
               ---> Cảm biến VL53L1X [VIN]
               ---> Màn hình OLED I2C [VCC]
               ---> Encoder động cơ Trái & Phải [VCC]
```

*(Khi nạp chương trình bằng ST-LINK/V2 trong lúc đang bật nguồn từ Pin LiPo 2S + Buck 3.3V, chỉ cắm 3 dây `SWDIO`, `SWCLK`, `GND` và rút dây `3.3V` của mạch nạp để tránh xung đột nguồn.)*

### **b) Bảng đấu nối tín hiệu STM32F103C8T6 Blue Pill (quy hoạch không xung đột)**

| Khối ngoại vi | Chân thiết bị | Chân STM32 Blue Pill | Chức năng / Ghi chú |
| :--- | :--- | :--- | :--- |
| **Hệ thống** | LED trạng thái | `PC13` | LED tích hợp trên board (Active LOW) |
| | Nút nhấn Start/Stop | `PA2` | Nối nút nhấn xuống `GND` (`INPUT_PULLUP`) |
| | Giao tiếp Debug / CLI | `PA9` (TX), `PA10` (RX) | `USART1` 115200 baud (giữ trống nối USB-TTL khi tinh chỉnh) |
| | Nạp chương trình SWD | `PA13` (SWDIO), `PA14` (SWCLK) | Cổng nạp ST-LINK/V2 (không tái sử dụng) |
| | Dự phòng / Giữ nguyên | `PA11/12` (USB), `PA15/PB3/PB4` (JTAG), `PC14/15` (LSE), `PA3` | Không chiếm dụng; `PA3` để dự phòng (VD: `XSHUT` VL53L1X hoặc đo áp pin) |
| **Driver TB6612FNG** | `STBY` | `PB0` | Cho phép cầu H (`HIGH` = chạy, `LOW` = nghỉ) |
| | `PWMA`, `AIN1`, `AIN2` | `PB6`, `PB12`, `PB13` | Động cơ Trái — `PB6` xuất PWM `TIM4_CH1` 20 kHz |
| | `PWMB`, `BIN1`, `BIN2` | `PB7`, `PB14`, `PB15` | Động cơ Phải — `PB7` xuất PWM `TIM4_CH2` 20 kHz |
| | `AO1/AO2`, `BO1/BO2` | Trực tiếp ra 2 động cơ | 2 dây cấp lực động cơ Trái (`A`) và Phải (`B`) |
| **Encoder (x4 phần cứng)** | Trái `C1`, `C2` | `PA0`, `PA1` | `TIM2_CH1`, `TIM2_CH2` (Encoder Mode 3, 16-bit) |
| | Phải `C1`, `C2` | `PA6`, `PA7` | `TIM3_CH1`, `TIM3_CH2` (Encoder Mode 3, 16-bit) |
| **Cảm biến BFD-1000** | `S1`, `S2`, `S3` | `PB5`, `PB8`, `PB9` | 3 mắt IR trái–giữa (chân `FT`) |
| | `S4`, `S5` | `PA4`, `PA5` | 2 mắt IR phải *(chuyển từ `PB10/PB11` để nhường cho `I2C2`; cấp nguồn BFD-1000 bằng 3.3V)* |
| | `SLP` (va chạm), `NEAR` (vật cản) | `PA8`, `PB1` | Công tắc va chạm đầu xe (`FT`) và cảm biến tiệm cận phía trước (`3.3V`) |
| **Bus `I2C2` dùng chung (`400 kHz`)** | `SCL` (VL53L1X & OLED) | `PB10` | `I2C2_SCL` (5V-tolerant `FT`, nối chung SCL của TOF400C và OLED) |
| | `SDA` (VL53L1X & OLED) | `PB11` | `I2C2_SDA` (5V-tolerant `FT`, nối chung SDA của TOF400C và OLED) |
| | Địa chỉ I2C | `0x29` (VL53L1X) & `0x3C` (OLED) | Hai địa chỉ độc lập trên cùng bus `I2C2`, không xung đột địa chỉ |

# **3\. Chương trình và nguyên lý vận hành**

## ***3.1. Luồng xử lý chính***

Chương trình điều khiển chạy trên vi điều khiển **STM32F103C8T6 (72 MHz, 128 KiB Flash)** theo chu kỳ vòng lặp điều khiển cố định **`CONTROL_PERIOD_MS = 5 ms` (tần số 200 Hz)**, sử dụng mốc thời gian `millis()` hoàn toàn không chặn (`non-blocking`).

**Cơ chế chia khe thời gian `I2C2` (Staggered Timeslice) bảo vệ vòng PID 200 Hz:**
Vì màn hình OLED 128×64 có bộ đệm `1024 byte` (nếu đẩy hết một lần qua I2C 400 kHz sẽ mất ~26 ms, làm vỡ chu kỳ 5 ms của PID) và cảm biến VL53L1X có chu kỳ đo `20 ms`, firmware áp dụng lịch chia khe xen kẽ ngay **sau khi** `encoder_update()` và `controller_update()` hoàn tất:
- **Khe 0 (mỗi 4 chu kỳ = `20 ms` / `50 Hz`):** gọi `tof_poll_step()` đọc non-blocking thanh ghi trạng thái dữ liệu sẵn sàng của VL53L1X (`0x0031`). Cảm biến được khởi tạo đúng trình tự STSW-IMG009 (chạy 1 lượt đo VHV đầu tiên khóa `0x0008`/`0x000B` và nạp `OSC_CALIBRATE_VAL 0x00DE`, sau đó đặt Short Distance Mode với **timing budget `15 ms` / inter-measurement `20 ms`** để thỏa điều kiện `IM >= TB + 4 ms` của hãng). Nếu chưa có mẫu mới chỉ tốn `~120 µs`; nếu có mẫu mới chỉ đọc 3 byte kết quả (`0x0089`, `0x0096`, dùng `STOP+START` tránh lỗi treo sequential frame trên STM32F1) + xóa ngắt (`0x0086`) tốn `< 0.7 ms`. Nếu đọc không hợp lệ (khoảng trống `> 1.3 m`), bộ lọc trung vị 3 mẫu được xóa sạch để không lưu giá trị cũ gây báo nhầm; toàn bộ giao dịch HAL I2C được giới hạn `-DI2C_TIMEOUT_TICK=4` (`<= 4 ms`) và tự ngắt `offline` sau 5 lỗi liên tiếp.
- **Khe 1, 2, 3 (`15 ms` còn lại trong mỗi `20 ms`):** gọi `oled_service_step()`, mỗi lần chỉ truyền **đúng 16 byte** (`1/8` trang màn hình, tốn `< 0.45 ms` tại `400 kHz`, nằm gọn trong bộ đệm TX 32 byte của `Wire`), có ngưỡng chịu lỗi 5 khung liên tiếp chống nhiễu EMI động cơ, ghép đủ khung hình hiển thị trực tiếp ở tốc độ ~5 Hz mà **không bao giờ làm trễ chu kỳ PID `5 ms`**.

Trình tự xử lý chính trong firmware (`src/main.cpp` và `src/controller.cpp`):
1. **Khởi tạo phần cứng (`setup`):** Nạp bảng cấu hình mặc định (`config_init_defaults`), khởi tạo LED `PC13`, nút nhấn `PA2`, `TIM4` PWM `20 kHz` (giữ `STBY = LOW`), `TIM2`/`TIM3` Encoder `x4`, 7 chân BFD-1000, bus `I2C2` (`PB10/PB11`, có xung phục hồi bus 9 nhịp nếu SDA bị kéo thấp), `tof_init()` (VL53L1X Short Mode `20 ms`), `oled_init()` (OLED `0x3C`) và `USART1` (`115200 baud`).
2. **Chờ xuất phát (`STATE_IDLE`):** Đèn `PC13` nháy nhịp `1 Hz`; OLED vẫn tự cập nhật trực tiếp thanh 5 mắt cảm biến, khoảng cách VL53L1X (`mm`), `NEAR`/`SLP` và RPM/quãng đường giúp kiểm tra nhanh tại vạch xuất phát. Nhấn nút `PA2` (hoặc gõ `mode run`) sẽ xóa bộ đếm encoder, xóa bộ nhớ PID/cửa sổ D, kéo `STBY = HIGH` và vào `STATE_FOLLOW`.
3. **Chu kỳ điều khiển 5 ms (`loop` -> `encoder_update` -> `controller_update` -> khe `I2C2`):**
   - Đọc `TIM2->CNT` và `TIM3->CNT` (xử lý tràn 16-bit bằng hiệu số `int16_t`), tích lũy quãng đường theo `mm` (`distance_mm`) và tính RPM trên **cửa sổ trượt `20 ms` (4 mẫu)**.
   - Đọc 7 tín hiệu BFD-1000 (`S1..S5`, `SLP`, `NEAR`) và lấy giá trị khoảng cách VL53L1X mới nhất đã lọc trung vị 3 mẫu.
   - Đánh giá máy trạng thái theo thứ tự ưu tiên: va chạm `SLP` (ưu tiên tuyệt đối) -> vật cản `VL53L1X`/`NEAR` (phanh dừng hoặc vòng né theo cấu hình) -> tiếp cận vùng đích (`STATE_FINISH_APPROACH`) -> xác nhận đảo màu nền theo quãng đường encoder (`>= 35 mm`) -> `11111` (ngã tư / vùng đích) -> `00000` (vùng đích khung viền / vượt đứt nét `85 mm` / tìm line) -> bám line PID với khâu D cửa sổ `20 ms`.

```mermaid
flowchart TD
    A["Bật nguồn STM32F103C8T6 (LiPo 2S 7.4V + Buck 3.3V)"] --> B["Khởi tạo TIM4 PWM 20 kHz, TIM2/3 Encoder x4, BFD-1000, I2C2 (VL53L1X + OLED), USART1"]
    B --> C["STATE_IDLE an toàn (STBY = LOW, OLED hiển thị live sensor + TOF)"]
    C --> D{"Nhấn nút PA2 hoặc lệnh 'mode run'?"}
    D -- "Chưa" --> C
    D -- "Có (Reset Encoder & PID, STBY = HIGH)" --> E["Đợi chu kỳ dt >= 5 ms (200 Hz)"]
    E --> F["encoder_update: quãng đường (mm) & RPM cửa sổ 20 ms"]
    F --> G["Đọc BFD-1000 (S1..S5, SLP, NEAR) + khoảng cách VL53L1X đã lọc"]
    G --> H{"SLP = 1?"}
    H -- "Có" --> STOP_OBS["Phanh Short-Brake -> STATE_OBSTACLE_STOP"]
    H -- "Không" --> H2{"VL53L1X <= 180 mm hoặc NEAR = 1?"}
    H2 -- "Có & obs_avoid=0" --> STOP_OBS
    H2 -- "Có & obs_avoid=1" --> AVOID["Vòng né encoder 3 pha (STATE_OBSTACLE_AVOID) -> về FOLLOW"]
    H2 -- "Không" --> I{"Đang STATE_FINISH_APPROACH?"}
    I -- "Có" --> FIN_APP["Tiến thẳng tới 220 mm (hoặc chạm viền sau) -> STATE_STOP_FINISH"]
    I -- "Không" --> J{"Mẫu đảo màu (active>=3 + 11110/01111) >= 4 chu kỳ & >= 35 mm?"}
    J -- "Có" --> INV["Đảo color_inverted, reset cửa sổ D & đọc lại cảm biến"]
    J -- "Không" --> K{"Số mắt thấy line (active_count)?"}
    INV --> K
    K -- "5 mắt (11111)" --> L{"Liên tục >= 80 mm (ô đen kín)?"}
    L -- "Chưa" --> CROSS["Đi thẳng base_pwm (STATE_CROSS_OR_FINISH)"]
    L -- "Đủ" --> FIN_APP
    K -- "0 mắt (00000)" --> M["Kiểm tra vào ô đích khung viền / Vượt đoạn đứt 85 mm / Xoay tìm line / Fail-safe 2000 ms"]
    K -- "1..4 mắt" --> N["PID vi sai (khâu D cửa sổ trượt 4 mẫu / 20 ms)"]
    CROSS --> O["Xuất TIM4 PWM 20 kHz ra TB6612FNG"]
    AVOID --> O
    M --> O
    N --> O
    O --> P["Khe I2C2 xen kẽ: Slot 0 đọc VL53L1X (<0.7ms) | Slot 1..3 đẩy 16B OLED (<0.45ms)"]
    P --> E
```

## ***3.2. Hiệu chuẩn và xử lý cảm biến***

### **a) Phân biệt line với nền, khoảng sáng gầm `>= 8 mm`, cực tính thực tế và lọc nhiễu**
- **Đặc điểm BFD-1000 & lưu ý kiểm tra cực tính thực tế:** Module BFD-1000 tích hợp sẵn bộ so sánh phần cứng trả về tín hiệu số (`HIGH`/`LOW`). Thông thường trên sân bạt PVC trắng không bóng và vạch đen `18 ± 2 mm`, bề mặt trắng phản xạ mạnh trả `HIGH (1)` còn vạch đen hấp thụ trả `LOW (0)` (`line_active_high = false`). **Tuy nhiên, các lô module BFD-1000 khác nhau trên thị trường có thể ngược cực tính đầu ra comparator**; vì vậy trước khi chạy thật, đội bắt buộc chạy lệnh `test line` trên vạch đen thật và bật `line invert` (hoặc `line slp invert`, `line near invert`) nếu thấy vạch đen đang hiển thị `0` thay vì `1`.
- **Khoảng sáng gầm `>= 8–10 mm` tương thích gờ giảm tốc cao `6 mm`:** Trên sa bàn HRC 2026 có 3 gờ giảm tốc kích thước `100 × 18 × 6 mm` cách nhau `100 mm`. Đội thiết kế gá thanh BFD-1000 với **khoảng sáng gầm tối thiểu `8–10 mm`** (vượt trên chiều cao `6 mm` của gờ ít nhất `2–4 mm` để tránh cạ/vướng gờ, vẫn nằm trong vùng đọc hiệu quả `2–12 mm` của TCRT5000). Sau khi cố định đúng độ cao này trên bạt PVC thật, đội chỉnh biến trở độ nhạy sao cho LED từng mắt chuyển mức dứt khoát tại mép vạch đen–trắng, kết hợp viền che sáng hai bên nếu ánh sáng hội trường mạnh. Tất cả các chân đọc (`PB5, PB8, PB9, PA4, PA5, PA8, PB1`) đều bật `INPUT_PULLUP` và dùng chung nguồn logic `3.3V` từ Buck để bảo vệ các chân `3.3V-only` (`PA4`, `PA5`, `PB1`).
- **Cải tiến chống báo nhầm đảo màu ở góc nhọn `60–80°` và hỗ trợ cung tròn (`11110`/`01111`):**
  - Ở góc nhọn `60–80°`, hai nhánh của góc chữ V có thể cùng nằm dưới 2 mắt không liền kề tạo ra mẫu `10100`, `10010`, `01010` hoặc `10001` (`active_count == 2`). Hàm `is_inverted_pattern()` mới **bắt buộc `active_count >= 3`** (loại bỏ triệt để toàn bộ mẫu góc nhọn 2 mắt và cả các mẫu 3 mắt liên tiếp `11100`/`01110`/`00111`), chỉ chấp nhận:
    - **Nhánh A (đường trắng kẹp giữa nền đen):** `active_count >= 3` và có ít nhất một mắt `0` kẹp giữa hai mắt `1` ở hai bên (`11011`, `10011`, `11001`, `10111`, `11101`).
    - **Nhánh B (mép cung tròn vùng đảo màu):** mẫu `11110` hoặc `01111` (4 mắt nền đen liên tiếp + 1 mắt đường trắng sát mép).
  - **Xác nhận bằng quãng đường encoder (`>= 35 mm`) + tối thiểu 4 chu kỳ (`20 ms`) & bảo vệ góc vuông/thoát đảo màu:** Ngã tư hoặc vạch cắt chéo chỉ dày `18 ± 2 mm` (< `35 mm`), nên dù đi chéo gặp `11110` cũng không bị đảo màu nhầm. Trong giai đoạn chờ xác nhận `< 35 mm`, mẫu mép `01111`/`11110` vẫn lưu lại hướng cua `s_last_error = ±1.5` để nếu gặp cua vuông chữ L (`01111` -> `00000`) xe lập tức xoay tìm đúng phía cua thay vì đi thẳng `GAP_HOLD`. Chỉ khi đi sâu vào vùng đảo màu `350–500 mm` đủ **`>= 35 mm`** (và tối thiểu 4 chu kỳ liên tiếp), firmware mới đảo `color_inverted` và reset sạch cửa sổ đạo hàm D. Khi đang ở chế độ đảo màu (`color_inverted == true`), mẫu toàn nền trắng (`s == 11111`, tức `black_s == 00000`) **tuyệt đối không bị nhận nhầm thành ô đích đen kín** mà sẽ thoát chế độ đảo màu sau `>= 35 mm` để về `GAP_HOLD`/`SEARCH` bắt lại line đen.
- **Xử lý khi mất line (`00000`) dựa trên quãng đường encoder:**
  - Nếu `|s_last_error| < 1.2` (xe vừa rời line ở gần tâm): vào `STATE_GAP_HOLD` giữ hướng lái nhẹ `bias = 2.0 * s_last_error` trong quãng đường **`gap_hold_dist_mm = 85 mm`** đo bằng encoder (kèm trần chống kẹt bánh `900 ms` khi có encoder — giúp tốc độ chậm ~20% PWM vẫn đi đủ `85 mm` — và dự phòng `350 ms` khi chưa gắn encoder). Nhờ đo theo `mm`, robot vượt đoạn đứt `50–70 mm` ổn định ở **mọi dải tốc độ** (không còn tình trạng quá ngắn khi chạy chậm hoặc vọt lố khi chạy nhanh như kiểu đếm `180 ms` cố định).
  - Nếu `|s_last_error| >= 1.2` (vừa trượt qua cua nhọn `60–80°`) hoặc đã đi hết `85 mm` trong `GAP_HOLD` mà vẫn `00000`: chuyển sang **quay đảo chiều vi sai (asymmetric differential counter-rotation)** (`STATE_SEARCH_LEFT` / `STATE_SEARCH_RIGHT`) với lệnh `+base_pwm` và `-0.8 * base_pwm` để xoay gấp theo cung rất hẹp về phía thấy line gần nhất.
  - **Cơ chế dừng an toàn chủ động (Fail-safe `2000 ms`):** Nếu tổng thời gian mất line chạm `2000 ms` (`search_timeout_ms`), robot phanh Short-Brake về `STATE_STOP_LOST`. Ngưỡng `2000 ms` được đặt thấp hơn mốc mất line `3 s` theo thể lệ nhằm mục đích **fail-safe**: dừng xe chủ động trước khi robot chạy lệch xa lộ trình và va vào các vật nhỏ trừ điểm đặt cách đường `300 mm`.
- **Xử lý cảm biến khoảng cách VL53L1X (TOF400C):** Chạy ở **Short Distance Mode** (phạm vi `~1.3 m`, chống nhiễu ánh sáng phòng tốt nhất), cấu hình **timing budget `15 ms` / inter-measurement `20 ms` (`50 Hz`)**, lọc trung vị 3 mẫu (`median3`, tự xóa bộ đệm khi gặp khoảng trống không hợp lệ) trước khi so với ngưỡng `obs_trigger_mm = 180 mm`.

### **b) Lưu đồ xử lý cảm biến**

```mermaid
flowchart TD
    S0["Gọi line_sensor_read(color_inverted)"] --> S1{"Chế độ giả lập HIL đang bật?"}
    S1 -- "Có" --> S2["Đọc mẫu 5-bit giả lập + SLP/NEAR/TOF mô phỏng"]
    S1 -- "Không" --> S3["Đọc GPIO: PB5, PB8, PB9, PA4, PA5, PA8, PB1"]
    S2 --> S4["Chuẩn hóa vạch đen: black_s[i] = line_active_high ? raw : !raw"]
    S3 --> S4
    S4 --> S5["Chuẩn hóa SLP và NEAR theo cờ cực tính"]
    S5 --> S6{"color_inverted == true?"}
    S6 -- "Không (Line đen nền trắng)" --> S7["s[i] = black_s[i]"]
    S6 -- "Có (Line trắng nền đen)" --> S8["s[i] = !black_s[i]"]
    S7 --> S9["Đếm active_count (0..5) + ghép khoảng cách VL53L1X (lọc median3)"]
    S8 --> S9
    S9 --> S10["Trả dữ liệu về controller_update()"]
```

### **c) Code xử lý cảm biến và chống báo nhầm đảo màu (`src/line_sensor.cpp` và `src/controller.cpp`)**

```cpp
// src/controller.cpp — Chỉ nhận mẫu đảo màu có >= 3 mắt active (loại góc nhọn 10100/10010)
// và hỗ trợ mép cung tròn 11110/01111 (được chốt bằng quãng đường encoder >= 35 mm)
bool is_inverted_pattern(const bool s[5], uint8_t active_count) {
    if (active_count < 3U || active_count >= 5U) {
        return false;
    }
    for (uint8_t i = 0U; i < 3U; ++i) {
        if (!s[i]) continue;
        for (uint8_t j = i + 1U; j < 4U; ++j) {
            if (s[j]) continue;
            for (uint8_t k = j + 1U; k < 5U; ++k) {
                if (s[k]) return true;  // 11011, 10011, 11001, 10111, 11101
            }
        }
    }
    const bool arc_right = s[0] && s[1] && s[2] && s[3] && !s[4]; // 11110
    const bool arc_left  = !s[0] && s[1] && s[2] && s[3] && s[4]; // 01111
    return arc_right || arc_left;
}
```

## ***3.3. Điều khiển chuyển động***

### **a) Cách xác định lệch line, làm mượt khâu D, đo RPM cửa sổ 20 ms và lưu ý dấu trộn bánh**
- **Xác định sai số lệch tâm line (`error`):** Năm mắt `S1..S5` từ trái sang phải có trọng số đối xứng `LINE_WEIGHTS = {-2.0, -1.0, 0.0, +1.0, +2.0}`:
  $$e(k) = \frac{\sum_{i=0}^{4} s_i \cdot w_i}{\sum_{i=0}^{4} s_i}$$
  Khi vạch `18 mm` nằm đè 2 mắt liền kề (`01100`, `00110`), công thức tạo các mức trung gian `±0.5`, `±1.5` (9 mức trên `[-2.0, +2.0]`). Quy ước: `e < 0` là vạch nằm bên trái tâm xe, `e > 0` là vạch nằm bên phải tâm xe.
- **Thuật toán PID rời rạc với khâu D cửa sổ trượt 4 mẫu (`20 ms`):**
  Trên cảm biến số 5 mắt BFD-1000, sai số nhảy bậc rời rạc (`0.5` hoặc `1.0`). Nếu tính đạo hàm trên 1 chu kỳ `5 ms` duy nhất, thành phần D sẽ bằng `0` phần lớn thời gian và giật xung nhọn tại đúng 1 chu kỳ chuyển mắt. Để khắc phục, firmware duy trì bộ đệm vòng `DERIV_WINDOW_SAMPLES = 4` mẫu (`20 ms`):
  $$D_{\text{raw}}(k) = \frac{e(k) - e(k-4)}{\sum_{m=0}^{3} \Delta t_m / 5.0}, \qquad u(k) = K_p \cdot e(k) + K_i \cdot I(k) + K_d \cdot D_{\text{raw}}(k)$$
  Cách làm này giữ nguyên tổng xung hãm khi đổi hướng nhưng giảm biên độ gai xung tức thời xuống **4 lần**, giúp động cơ quay êm hơn hẳn. Khi khởi chạy hoặc vừa bắt lại line (`s_first_follow_cycle || reacquired`), toàn bộ 4 ô bộ đệm được gán bằng `error` hiện tại để `D = 0` (chống giật đạo hàm). Mặc định `Ki = 0.0` (chạy PD) và vẫn kẹp chống bão hòa tích phân `s_integral ∈ [-50, +50]`.
- **Trộn vi sai hai bánh & quy trình kiểm tra dấu trộn thực tế:**
  $$\text{PWM}_L = \text{BasePWM} + u(k), \qquad \text{PWM}_R = \text{BasePWM} - u(k)$$
  Kiểm chứng dấu vật lý: khi line lệch trái (`e < 0`) → `u < 0` → `PWM_L < PWM_R` → bánh trái chạy chậm hơn bánh phải → xe rẽ trái ôm lại vạch. **Lưu ý thực nghiệm bắt buộc trước khi thả sân:** kê xe lên cao chạy `test motor` và `test enc` để xác nhận lệnh `+PWM` làm **cả hai bánh quay tiến về phía trước** và **cả hai encoder tăng dương**; nếu bánh nào quay ngược hoặc đếm âm thì đảo mềm ngay bằng `m inv L|R` và `enc inv L|R` (hoặc đảo dây `AO1/AO2`, `BO1/BO2`).
- **Bảo vệ động cơ 6V khi dùng pin LiPo 2S 7.4V:** Hàm `motor_set_pwm()` kẹp đầu ra trong `[-78%, +78%]` để điện áp hiệu dụng trên động cơ DC 6V luôn nằm trong vùng an toàn (~5.8V–6.5V) ngay cả khi pin LiPo 2S sạc đầy `8.4V`, và xuất PWM phần cứng `20 kHz` qua thanh ghi `TIM4->CCR1` (`PB6`), `TIM4->CCR2` (`PB7`).
- **Đo vận tốc RPM và quãng đường bằng Encoder `x4` (cửa sổ trượt `20 ms`):**
  Ở chu kỳ `5 ms`, số xung encoder đếm được chỉ vài xung nên tính RPM tức thời trên `5 ms` sẽ bị sai số lượng tử rất lớn. Module `encoder.cpp` sử dụng bộ đệm vòng **`ENC_RPM_WINDOW_SAMPLES = 4` mẫu (`20 ms`)** cộng dồn `delta_ticks` và `dt_ms` trong cả cửa sổ `20 ms` để tính RPM mượt và chính xác hơn gấp 4 lần (riêng các lệnh đo dài `>= 50 ms` như `test rpm` 1000 ms sẽ tính trực tiếp trên toàn cửa sổ đo). Đồng thời, `encoder_get_distance_avg_mm()` quy đổi xung ra quãng đường (`mm`) theo công thức $\Delta s = \Delta\text{ticks} \cdot \frac{\pi \cdot D_{\text{bánh}}}{\text{CPR}}$ để dẫn đường cho `GAP_HOLD`, xác nhận đảo màu, dừng ô đích và vòng né vật cản. Vòng bám line hiện vẫn xuất PWM vi sai trực tiếp (vòng kín tốc độ từng bánh bằng encoder là bước mở rộng sau vòng Show-off).

### **b) Tham số chính và cách lựa chọn**

| Tham số (`include/config.h`) | Giá trị mặc định | Cơ sở lựa chọn |
| :--- | :---: | :--- |
| `CONTROL_PERIOD_MS` | `5 ms` (`200 Hz`) | Vòng lặp nhanh hơn nhiều đáp ứng cơ học động cơ giảm tốc; khe `I2C2` xen kẽ tốn `< 0.7 ms` không gây trễ |
| `PWM_FREQ_HZ` | `20000 Hz` | Ngoài ngưỡng nghe, giảm gợn dòng và tổn hao nhiệt trên TB6612FNG |
| `DEFAULT_PWM_MAX_PERCENT` | `78.0 %` | Giới hạn áp trung bình ~6V cho động cơ DC 6V khi cấp nguồn từ **pin LiPo 2S 7.4V (8.4V đầy)** |
| `DEFAULT_BASE_PWM` | `35.0 %` | Tốc độ nền thử nghiệm vượt ngưỡng tĩnh (`pwm_deadzone = 15%`), ưu tiên ổn định trước khi nâng tốc |
| `DEFAULT_KP` / `KI` / `KD` | `18.0` / `0.0` / `8.0` | `Kp = 18` tạo lực rẽ đủ lớn ở `e = ±2.0`; `Ki = 0` tránh vọt lố sau cua; `Kd = 8.0` phù hợp với độ lợi cửa sổ đạo hàm 4 mẫu (`20 ms`) |
| `DEFAULT_ENC_CPR` / `WHEEL_DIAM` | `440.0` / `44.0 mm` | Giá trị khởi điểm cho động cơ giảm tốc 500 RPM + bánh 44 mm; hiệu chuẩn trực tiếp trên xe bằng `test rev`, `enc cpr`, `enc wheel` |
| `DEFAULT_GAP_HOLD_DIST_MM` | `85.0 mm` | Đo bằng encoder, bao trọn đoạn đứt line `50–70 mm` không phụ thuộc tốc độ (trần chống kẹt `900 ms` khi có encoder; dự phòng `350 ms` khi không có encoder) |
| `DEFAULT_INVERT_CONFIRM_MM` | `35.0 mm` (`>= 4` chu kỳ) | Lớn hơn rõ rệt bề rộng vạch giao lộ `18 ± 2 mm`, ngăn báo nhầm đảo màu trên ngã tư và cung tròn `11110`/`01111` |
| `DEFAULT_FINISH_SOLID_MM` / `ENTER_MM` | `80.0 mm` / `220.0 mm` | Xác nhận chắc chắn ô đích đen kín (> `80 mm`) và canh xe tiến đủ `220 mm` từ mép ô `300 × 300 mm` để cả hình chiếu xe lọt gọn vào trong |
| `DEFAULT_OBS_TRIGGER_MM` | `180 mm` | Ngưỡng phát hiện vật cản `Ø20×50` / `20×20×50 mm` từ VL53L1X đủ sớm để phanh hoặc mở cung vòng né |

### **c) Lưu đồ điều khiển chuyển động**

```mermaid
flowchart TD
    M0["Vào nhánh bám line (1 <= active_count <= 4)"] --> M1["Tính sai số trọng số: error = sum(s[i]*LINE_WEIGHTS[i]) / active_count"]
    M1 --> M2{"Chu kỳ đầu hoặc vừa bắt lại line?"}
    M2 -- "Có" --> M3["Nạp đầy 4 ô cửa sổ s_err_hist[0..3] = error (chặn xung D)"]
    M2 -- "Không" --> M4["Lấy oldest_err từ 4 chu kỳ trước (20 ms) và cập nhật bộ đệm vòng"]
    M3 --> M4
    M4 --> M5["Tính derivative = (error - oldest_err) / (win_dt_ms / 5.0)"]
    M5 --> M6["Cập nhật tích phân s_integral (kẹp [-50, +50]) & lưu s_last_error = error"]
    M6 --> M7["pid_out = Kp*error + Ki*s_integral + Kd*derivative"]
    M7 --> M8["Trộn vi sai: PWM_L = base_pwm + pid_out | PWM_R = base_pwm - pid_out"]
    M8 --> M9["Kẹp giới hạn [-78%, +78%] (bảo vệ motor 6V trên LiPo 2S)"]
    M9 --> M10["Đặt chiều AIN1/2, BIN1/2 & ghi TIM4->CCR1, TIM4->CCR2 (20 kHz)"]
```

### **d) Code điều khiển chuyển động (`src/controller.cpp` và `src/encoder.cpp`)**

```cpp
// src/controller.cpp — Khâu D cửa sổ trượt 4 mẫu (20 ms) chống gai trên cảm biến số
if (s_first_follow_cycle || reacquired) {
    reset_derivative_window(error);
    s_first_follow_cycle = false;
}
const uint32_t eff_dt_ms = (dt_ms > 0U) ? dt_ms : CONTROL_PERIOD_MS;
const float oldest_err     = s_err_hist[s_err_hist_idx];
s_err_hist[s_err_hist_idx] = error;
s_dt_hist[s_err_hist_idx]  = eff_dt_ms;
s_err_hist_idx = static_cast<uint8_t>((s_err_hist_idx + 1U) % DERIV_WINDOW_SAMPLES);

uint32_t win_dt_ms = 0U;
for (uint8_t i = 0U; i < DERIV_WINDOW_SAMPLES; ++i) win_dt_ms += s_dt_hist[i];
const float win_norm   = static_cast<float>(win_dt_ms) / static_cast<float>(CONTROL_PERIOD_MS);
const float derivative = (error - oldest_err) / win_norm;

const float pid_out = (g_cfg.kp * error) + (g_cfg.ki * s_integral) + (g_cfg.kd * derivative);
motor_set_pwm(g_cfg.base_pwm + pid_out, g_cfg.base_pwm - pid_out);
```

```cpp
// src/encoder.cpp — Tính RPM trên cửa sổ trượt 20 ms (4 mẫu x 5 ms) và quãng đường (mm)
s_win[s_win_idx] = RpmSample{ dl, dr, dt_ms };
s_win_idx = static_cast<uint8_t>((s_win_idx + 1U) % ENC_RPM_WINDOW_SAMPLES);
if (s_win_count < ENC_RPM_WINDOW_SAMPLES) ++s_win_count;

int32_t sum_l = 0, sum_r = 0; uint32_t sum_dt = 0U;
for (uint8_t i = 0U; i < s_win_count; ++i) {
    sum_l += s_win[i].dl; sum_r += s_win[i].dr; sum_dt += s_win[i].dt_ms;
}
const float factor = 60000.0f / (g_cfg.enc_cpr * static_cast<float>(sum_dt));
s_rpm_l = static_cast<float>(sum_l) * factor;
s_rpm_r = static_cast<float>(sum_r) * factor;
```

## ***3.4. Nhận diện thử thách và dừng robot***

### **a) Các trạng thái đã triển khai và cơ chế dừng**
Hệ thống sử dụng máy trạng thái hữu hạn gồm **12 trạng thái** (`enum RobotState` trong `include/controller.h`). Khi gặp điều kiện dừng, hàm `motor_brake()` kéo đồng thời `AIN1 = AIN2 = BIN1 = BIN2 = HIGH` với `CCR1 = CCR2 = 100%` kích hoạt phanh ngắn mạch (**Short-Brake**) trên TB6612FNG giúp dừng dứt khoát.

| Trạng thái | Điều kiện chuyển trạng thái | Hành vi xử lý | Đối chiếu thử thách HRC 2026 |
| :--- | :--- | :--- | :--- |
| `STATE_IDLE` | Bật nguồn, bấm `PA2` dừng, hoặc lệnh `stop` | Thả trôi motor, `STBY = LOW`, LED `PC13` nháy 1 Hz, OLED cập nhật live | Trạng thái chờ an toàn tại vạch xuất phát |
| `STATE_FOLLOW` | Nhấn `PA2` chạy và có `1..4` mắt thấy vạch đen | Chạy PID vi sai 200 Hz (khâu D cửa sổ `20 ms`) | Bám line `18 ± 2 mm` và cung tròn `R >= 100 mm` |
| `STATE_INVERTED_FOLLOW` | Mẫu đảo màu (`active_count >= 3` hoặc `11110`/`01111`) giữ `>= 4` chu kỳ **và `>= 35 mm` encoder** | Đảo cờ `color_inverted`, reset cửa sổ D và tiếp tục bám line trắng bằng PID | Khu vực đảo màu `350–500 mm` (cả đường thẳng lẫn cung tròn), chống báo nhầm góc nhọn `60–80°` |
| `STATE_CROSS_OR_FINISH` | Cả 5 mắt cùng bắt line (`11111`) | Chạy thẳng `base_pwm`, đo liên tục quãng đường từ mép vào bằng encoder | Băng qua nút giao vuông góc (`~20 mm`); nếu `>= 80 mm` chuyển sang `FINISH_APPROACH` (ô đen kín) |
| `STATE_FINISH_APPROACH` | Xác nhận ô đích đen kín (`11111 >= 80 mm`) **hoặc** vào ô khung viền (`11111 >= 10 mm` rồi `00000`, chế độ `border`/`auto`; không kích hoạt khi đang `color_inverted`) | Giảm tốc nhẹ (`0.75 * base_pwm`) đi thẳng đến `finish_enter_mm = 220 mm` (hoặc gặp viền sau ở `>= 150 mm`); tự hủy về `FOLLOW` nếu gặp lại vạch hẹp trong `< 45 mm` hoặc vạch tâm `S3` trong `< 120 mm` | Canh toàn bộ hình chiếu robot (`<= 250 mm`) lọt gọn vào ô đích `300 × 300 mm` *(chế độ `solid`/`border`/`auto` chọn qua CLI)* |
| `STATE_STOP_FINISH` | Hoàn tất quãng tiến `220 mm` hoặc chạm viền sau ô đích | Phanh gấp **Short-Brake**, đứng yên tại đích | Hoàn thành điều kiện dừng hợp lệ trong ô `300 × 300 mm` |
| `STATE_GAP_HOLD` | Mất 5 mắt (`00000`) khi `\|s_last_error\| < 1.2` | Giữ hướng lái nhẹ `bias = 2 * s_last_error` trong quãng đường **`85 mm`** đo bằng encoder (trần chống kẹt `900 ms` khi có encoder; dự phòng `350 ms` khi không có encoder) | Vượt đoạn đứt line `50–70 mm` ổn định ở mọi tốc độ (kể cả tốc độ chậm ~20% PWM) và rung ngắn khi qua gờ cao `6 mm` |
| `STATE_SEARCH_LEFT` / `STATE_SEARCH_RIGHT` | Mất line (`00000`) khi `\|s_last_error\| >= 1.2` hoặc hết `85 mm` của `GAP_HOLD` | **Quay đảo chiều vi sai** (`+base_pwm` / `-0.8 * base_pwm`) xoay gấp theo cung hẹp về phía thấy line cuối cùng | Xử lý cua nhọn `60–80°` và tự quay đầu khi đi vào ngõ cụt |
| `STATE_STOP_LOST` | Tổng thời gian mất line (`00000` hoặc vòng né quá hạn) đạt `2000 ms` | Phanh gấp **Short-Brake** dừng hẳn xe | **Fail-safe chủ động** trước mốc `3 s`, tránh chạy lệch va vật nhỏ trừ điểm cách đường `300 mm` |
| `STATE_OBSTACLE_STOP` | Công tắc va chạm `SLP = 1` (**ưu tiên tuyệt đối**), hoặc `VL53L1X <= 180 mm` / `NEAR = 1` khi `obs avoid = 0` | Lập tức kích hoạt **Short-Brake** trong chu kỳ `5 ms` | Phanh dừng an toàn trước vật cản (`Ø20×50` / `20×20×50 mm`) khi trình diễn vòng Show-off |
| `STATE_OBSTACLE_AVOID` | `VL53L1X <= 180 mm` hoặc `NEAR = 1` khi bật `obs avoid = 1` | Vòng né dẫn đường bằng encoder 3 pha (lách ra `55 mm` lệch bánh -> vượt ngang `140 mm` -> bo về `170 mm`, bắt lại `S1..S5` lập tức về `FOLLOW`, giám sát trần `2000 ms`) | Khung né vật cản `20×20×50 mm` giữ xe trong hành lang `300 mm` và dưới mốc `3 s` *(đã kiểm chứng trên HIL S9, sẽ hiệu chỉnh thực địa cho vòng loại)* |

### **b) Lưu đồ chuyển trạng thái nhận diện thử thách và dừng robot**

```mermaid
stateDiagram-v2
    [*] --> STATE_IDLE
    STATE_IDLE --> STATE_FOLLOW : "Nhấn PA2 / mode run"

    STATE_FOLLOW --> STATE_OBSTACLE_STOP : "SLP=1 hoặc (TOF/NEAR & avoid=0)"
    STATE_FOLLOW --> STATE_OBSTACLE_AVOID : "TOF<=180mm / NEAR=1 & avoid=1"
    STATE_OBSTACLE_AVOID --> STATE_FOLLOW : "Pha 2 bắt lại line S1..S5"
    STATE_OBSTACLE_AVOID --> STATE_OBSTACLE_STOP : "SLP=1 (ưu tiên tuyệt đối)"
    STATE_OBSTACLE_AVOID --> STATE_STOP_LOST : "Quá 2000 ms fail-safe"

    STATE_FOLLOW --> STATE_INVERTED_FOLLOW : "Mẫu đảo màu (>=3 mắt / 11110) >= 35 mm"
    STATE_INVERTED_FOLLOW --> STATE_FOLLOW : "Thoát đảo màu >= 35 mm"

    STATE_FOLLOW --> STATE_CROSS_OR_FINISH : "5 mắt (11111)"
    STATE_CROSS_OR_FINISH --> STATE_FOLLOW : "Thoát giao lộ (< 80 mm -> 1..4 mắt)"
    STATE_CROSS_OR_FINISH --> STATE_FINISH_APPROACH : "11111 >= 80 mm (ô kín) hoặc 11111->00000 (ô viền)"
    STATE_FINISH_APPROACH --> STATE_FOLLOW : "Hủy nếu gặp lại vạch hẹp (< 45 mm)"
    STATE_FINISH_APPROACH --> STATE_STOP_FINISH : "Tiến đủ 220 mm hoặc chạm viền sau (>= 150 mm)"

    STATE_FOLLOW --> STATE_GAP_HOLD : "00000 & |last_err| < 1.2"
    STATE_FOLLOW --> STATE_SEARCH_LEFT : "00000 & last_err <= -1.2"
    STATE_FOLLOW --> STATE_SEARCH_RIGHT : "00000 & last_err >= +1.2"

    STATE_GAP_HOLD --> STATE_FOLLOW : "Bắt lại line (< 85 mm)"
    STATE_GAP_HOLD --> STATE_SEARCH_LEFT : "Quá 85 mm & last_err <= 0"
    STATE_GAP_HOLD --> STATE_SEARCH_RIGHT : "Quá 85 mm & last_err > 0"

    STATE_SEARCH_LEFT --> STATE_FOLLOW : "Bắt lại line"
    STATE_SEARCH_RIGHT --> STATE_FOLLOW : "Bắt lại line"
    STATE_SEARCH_LEFT --> STATE_STOP_LOST : "Mất line >= 2000 ms (Fail-safe)"
    STATE_SEARCH_RIGHT --> STATE_STOP_LOST : "Mất line >= 2000 ms (Fail-safe)"
```

## ***3.5. Thư viện và mã tham khảo***

| Tên thư viện / Dự án | Nguồn GitHub / Tài liệu | Phần sử dụng / tham khảo | Phần đội tự viết và chỉnh sửa |
| :--- | :--- | :--- | :--- |
| **Arduino_Core_STM32** (`Wire`, core) | https://github.com/stm32duino/Arduino_Core_STM32 | Khởi tạo xung nhịp 72 MHz, `millis()`/`micros()`, `USART1 Serial` và lớp `TwoWire` phần cứng cho `I2C2 (PB10/PB11)` | Tự viết cấu hình thanh ghi trực tiếp cho `TIM4` (PWM 20 kHz `PB6/PB7`), `TIM2`/`TIM3` (Encoder `x4` 16-bit), phục hồi bus `I2C2` 9 nhịp xung, giới hạn `-DI2C_TIMEOUT_TICK=4` (`<= 4 ms`) và lịch chia khe I2C không chặn |
| **platform-ststm32 (PlatformIO)** | https://github.com/platformio/platform-ststm32 | Toolchain `arm-none-eabi-gcc` và nạp OpenOCD/ST-LINK cho `bluepill_f103c8_128k` | Cấu hình 3 môi trường (`bluepill_f103c8`, `test_line`, `bluepill_swd_test`), khai thác đúng `128 KiB Flash` vật lý của chip, hạ tốc độ SWD `240 kHz` và thêm chế độ quét 22 chân qua RAM |
| **ST VL53L1X ULD (STSW-IMG009) & Pololu VL53L1X** | https://github.com/pololu/vl53l1x-arduino | Tham khảo bảng thanh ghi mặc định 91 byte (`0x002D..0x0087`), trình tự hiệu chuẩn VHV lượt đầu (`0x0008`/`0x000B`), `OSC_CALIBRATE_VAL` và Short Mode (`15 ms` budget / `20 ms` IM) | Tự viết driver siêu gọn `src/tof_sensor.cpp` đọc hoàn toàn **non-blocking** (`< 0.7 ms`, dùng `STOP+START` tránh lỗi treo I2C STM32F1), lọc trung vị 3 mẫu tự xóa khi mất mục tiêu, tự ngắt sạch sau 5 lỗi và hỗ trợ bơm giả lập HIL |
| **SSD1306 / SH1106 Datasheet** | Chuẩn giao thức I2C Page Addressing (`0x3C`) | Tham khảo chuỗi lệnh khởi tạo màn hình OLED 128×64 chế độ trang (Page Mode) | Tự viết driver `src/oled_ui.cpp` dùng font 5×7 gọn 320 byte, chia nhỏ truyền **16 byte/lần** (`< 0.45 ms`) xen kẽ trên `I2C2`, ngưỡng chịu 5 lỗi EMI liên tiếp và hỗ trợ chuyển nóng SSD1306/SH1106 |
| **LineFollower-Kwark** | https://github.com/konrad1s/LineFollower-Kwark | Tham khảo kiến trúc tách module điều khiển có đọc encoder trên họ STM32 | Viết lại hoàn toàn cho STM32F103C8T6, bổ sung đo quãng đường `mm`, RPM cửa sổ trượt `20 ms` và máy trạng thái 12 trạng thái cho HRC 2026 |
| **STM32-Line-Follower-with-PID** | https://github.com/sametoguten/STM32-Line-Follower-with-PID | Tham khảo vòng lặp PID bám line trên STM32F103C8 | Viết mới `controller.cpp` dùng khâu D cửa sổ trượt 4 mẫu (`20 ms`), chống giật đạo hàm, chống bão hòa tích phân và phanh ngắn mạch trên TB6612FNG |
| **LineFollower-Robot** & **line_follower_stm** | https://github.com/leonas-kratos/LineFollower-Robot ; https://github.com/l1h2/line_follower_stm | Tham khảo sơ đồ ghép nối cụm 5 mắt IR + TB6612FNG + encoder và tư duy máy trạng thái | Quy hoạch chân không xung đột cho Blue Pill (tách `PA4/PA5` cho `S4/S5`, mở `I2C2 PB10/PB11`), xây dựng CLI đầy đủ (`test pins/line/tof/oled/motor/enc/rpm/rev`, `i2c scan`) và 9 kịch bản HIL (`sim_scenarios.cpp`) |

## ***3.6. Minh chứng chương trình***

### ***3.6.1. Ảnh minh chứng***

* Ảnh tổng thể robot (Các góc chụp khác nhau, thể hiện rõ vị trí pin LiPo 2S 7.4V, cảm biến BFD-1000 cao `>= 8–10 mm`, VL53L1X phía trước và màn hình OLED vuông phía trên)  
* Ảnh quá trình thực hiện (lắp ráp, biên dịch sạch 3 môi trường trên PlatformIO, kết quả quét thông mạch chân GPIO `BLUE PILL PIN HEALTH SCAN` qua ST-LINK/V2, kết quả `i2c scan` phát hiện `0x29` + `0x3C`, và log chạy giả lập 9/9 kịch bản HIL)

\[Chèn ảnh hoặc liên kết Drive chứa ảnh minh chứng tại đây\]

### ***3.6.2. Video sản phẩm***

Khuyến nghị một video sản phẩm dài khoảng 2–4 phút, quay ngang 16:9 ở 1080p, 30 fps; nếu thiết bị hạn chế, ưu tiên hình rõ và tệp xem ổn định. Thời lượng này dành cho video nộp trước, không thay đổi thời lượng trình bày 03–05 phút theo thể lệ. Video cần có các thông tin sau:

* Giới thiệu thành viên đội (`newBt4pc0de`), bảng thi (`Sinh viên`)  
* Tổng thể robot, nguồn **Pin LiPo 2S 7.4V + Buck 3.3V**, vi điều khiển STM32F103C8T6 Blue Pill, cụm cảm biến BFD-1000, cảm biến khoảng cách **VL53L1X (TOF400C)**, màn hình **OLED vuông I2C** và mạch công suất TB6612FNG  
* Quá trình lắp ráp, kiểm thử từng khối phần cứng (Serial CLI / OLED) và chạy thử của đội

*Video có thể được sử dụng vào mục đích truyền thông.*

\[Chèn đường dẫn (link) video tại đây\]
