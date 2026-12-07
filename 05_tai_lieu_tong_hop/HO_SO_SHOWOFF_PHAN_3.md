# **3. Chương trình và nguyên lý vận hành**

## ***3.1. Luồng xử lý chính***

Chương trình điều khiển trên vi điều khiển **STM32F103C8T6 (Blue Pill, xung nhịp 72 MHz)** được thiết kế theo kiến trúc **vòng lặp thời gian thực chu kỳ cố định `5 ms` (tần số `200 Hz`)**, không sử dụng `delay()` gây nghẽn trong quá trình dò line. Khi cấp nguồn, hệ thống luôn khởi động ở trạng thái an toàn **`STATE_IDLE`** (chân `STBY` của TB6612FNG ở mức `LOW`, hai động cơ ngắt hoàn toàn) cho đến khi nhận lệnh xuất phát từ nút nhấn vật lý (`PA2`) hoặc giao diện Serial CLI (`115200 baud`).

Trong mỗi chu kỳ điều khiển `5 ms`:
1. **Đọc & chuẩn hóa cảm biến:** Thu thập đồng thời 5 mắt hồng ngoại dò line (`S1..S5`), công tắc hành trình va chạm trước (`SLP`) và cảm biến tiệm cận vật cản (`NEAR`), sau đó chuẩn hóa theo cực tính và trạng thái màu nền (line đen nền trắng hoặc line trắng nền đen).
2. **Cập nhật Encoder phần cứng:** Đọc bộ đếm xung vuông góc `x4` trực tiếp từ thanh ghi phần cứng `TIM2` (bánh trái) và `TIM3` (bánh phải) để tính vận tốc thực tế (RPM) và quãng đường mà không làm gián đoạn CPU bởi ngắt ngoài.
3. **Máy trạng thái (FSM) & kiểm tra an toàn ưu tiên cao:** Kiểm tra vật cản/va chạm trước tiên, tiếp theo kiểm tra vùng đảo màu line, giao lộ/vạch đích (`11111`), mất line/đứt nét (`00000`), hoặc bám line bình thường.
4. **Tính toán luật điều khiển PID:** Tính sai số vị trí trọng số `error` trong khoảng `[-2.0, +2.0]`, cập nhật các thành phần `P`, `I`, `D` (có chống bão hòa tích phân và chống giật đạo hàm khi bắt lại line).
5. **Xuất xung công suất động cơ & kiểm tra dừng:** Quy đổi đầu ra điều khiển thành độ rộng xung PWM `20 kHz` trên `TIM4_CH1/CH2` (`PB6/PB7`) kết hợp giới hạn áp an toàn (`78%`), hoặc kích hoạt phanh điện tử ngắn mạch (**Active Short-Brake**) ngay lập tức khi vào trạng thái dừng.

```mermaid
flowchart TD
    A["Khởi động nguồn STM32F103C8T6 (72 MHz)"] --> B["Khởi tạo cấu hình mặc định, GPIO, USART1 (115200)"]
    B --> C["Khởi tạo TIM4 PWM 20 kHz (PB6/PB7) & TIM2/TIM3 Encoder x4"]
    C --> D["Vào trạng thái an toàn STATE_IDLE (TB6612 STBY = LOW)"]
    D --> E{"Nhấn nút PA2 hoặc lệnh 'mode run'?"}
    E -- "Chưa" --> D
    E -- "Có (Bật STBY = HIGH)" --> F["Đợi đủ chu kỳ điều khiển dt = 5 ms (200 Hz)"]
    F --> G["Đọc & chuẩn hóa cảm biến S1..S5, SLP, NEAR + Cập nhật Encoder"]
    G --> H{"SLP = 1 hoặc NEAR = 1? (Vật cản / Va chạm)"}
    H -- "Có" --> STOP_OBS["Phanh gấp Short-Brake -> STATE_OBSTACLE_STOP"]
    H -- "Không" --> I{"Nhận diện mẫu đảo màu 4 chu kỳ liên tiếp?"}
    I -- "Có" --> INV["Đảo cờ color_inverted & xóa tích phân PID"]
    I -- "Không" --> J{"Số mắt nhìn thấy line (active_count)?"}
    INV --> J
    J -- "5 mắt (11111)" --> K{"Duy trì >= 250 ms?"}
    K -- "Chưa (< 250 ms)" --> CROSS["Đi thẳng Base PWM qua giao lộ (STATE_CROSS_OR_FINISH)"]
    K -- "Đủ (>= 250 ms)" --> STOP_FIN["Phanh gấp Short-Brake -> STATE_STOP_FINISH (Về đích)"]
    J -- "0 mắt (00000)" --> L{"Mất line >= 2000 ms?"}
    L -- "Có" --> STOP_LOST["Phanh gấp Short-Brake -> STATE_STOP_LOST (Dừng an toàn)"]
    L -- "Chưa" --> M["Xử lý đứt nét (GAP_HOLD <= 180 ms) hoặc Quay tìm line (SEARCH_L/R)"]
    J -- "1..4 mắt" --> N["Tính sai số trọng số error & thuật toán PID (STATE_FOLLOW)"]
    CROSS --> O["Xuất xung TIM4 PWM 20 kHz ra TB6612FNG"]
    M --> O
    N --> O
    O --> P{"Nhấn nút PA2 dừng khẩn cấp?"}
    P -- "Có" --> D
    P -- "Không" --> F
```

---

## ***3.2. Hiệu chuẩn và xử lý cảm biến***

### **a) Nguyên lý phân biệt line với nền, ngưỡng và ảnh hưởng ánh sáng**
- **Phần cứng cảm biến:** Đội sử dụng cụm cảm biến dò line 9 chân **BFD-1000** gồm 5 cặp thu–phát hồng ngoại dò đường (`S1..S5` bố trí từ trái sang phải), 1 công tắc hành trình va chạm đầu xe (`SLP`) và 1 cảm biến hồng ngoại phát hiện vật cản phía trước (`NEAR`). Các chân tín hiệu `S1..S5` và `SLP` được đưa vào nhóm chân **5V-tolerant (`FT`)** trên STM32F103 (`PB5, PB8, PB9, PB10, PB11, PA8`) kèm điện trở kéo lên nội (`INPUT_PULLUP`) để chống nhiễu thả nổi.
- **Ngưỡng phân biệt cứng + hiệu chuẩn cơ khí:** Mạch so sánh op-amp tích hợp trên BFD-1000 chuyển đổi cường độ phản xạ hồng ngoại thành mức logic số rõ rệt: nền trắng phản xạ mạnh trả về mức `HIGH (1)`, vạch line đen hấp thụ tia hồng ngoại trả về mức `LOW (0)`. Đội giữ khoảng cách gầm mắt đọc tới mặt sân cố định và tinh chỉnh chiết áp độ nhạy để ngưỡng cắt nằm chính giữa mức phản xạ nền trắng và vạch đen, giúp giảm ảnh hưởng của ánh sáng môi trường trong nhà thi đấu.
- **Chuẩn hóa cực tính mềm & chống nhiễu đảo màu:** Phần mềm hỗ trợ đảo cực tính tức thời (`line_active_high`, `slp_active_high`, `near_active_high`) qua lệnh CLI mà không cần nạp lại code. Đặc biệt, khi đi vào khu vực **đảo màu sân (line trắng trên nền đen)**, hàm `is_inverted_pattern()` nhận diện mẫu bit đặc trưng có điểm `0` kẹp giữa hai bên là `1` (như `11011`, `10011`, `11001`) và yêu cầu **xác nhận liên tiếp `4` chu kỳ (`20 ms`)** mới chuyển sang chế độ đảo bit `color_inverted` nhằm lọc nhiễu mép vạch hoặc bóng đổ thoáng qua.
- **Xử lý khi không nhìn thấy line (`00000`):** Thay vì gán sai số bằng `0` (khiến robot lao thẳng khỏi cua gắt), hệ thống lưu lại dấu và độ lớn sai số hợp lệ gần nhất (`s_last_error`). Nếu trước đó robot đang bám gần tâm (`|s_last_error| < 1.2`), robot hiểu là **đoạn line đứt nét** và giữ hướng lái nhẹ trong tối đa `180 ms` (`STATE_GAP_HOLD`); nếu trước đó lệch sát mép ngoài (`|s_last_error| >= 1.2`) hoặc hết `180 ms` chưa thấy lại line, robot lập tức quay tại chỗ về phía nhìn thấy line cuối cùng (`STATE_SEARCH_LEFT` / `STATE_SEARCH_RIGHT`).

### **b) Lưu đồ xử lý và chuẩn hóa tín hiệu cảm biến**

```mermaid
flowchart TD
    S0["Bắt đầu đọc cảm biến (line_sensor_read)"] --> S1{"Đang bật giả lập HIL (s_sim_enabled)?"}
    S1 -- "Có" --> S2["Lấy bit mẫu từ bộ kịch bản giả lập (s_sim_mask_lr)"]
    S1 -- "Không" --> S3["Đọc mức logic GPIO: PB5, PB8, PB9, PB10, PB11, PA8, PB1"]
    S2 --> S4["Chuẩn hóa cực tính vạch đen: black_s[i] = line_active_high ? raw : !raw"]
    S3 --> S4
    S4 --> S5["Chuẩn hóa cực tính công tắc SLP & cảm biến vật cản NEAR"]
    S5 --> S6{"Đang ở vùng đảo màu (color_inverted == true)?"}
    S6 -- "Không (Line đen nền trắng)" --> S7["s[i] = black_s[i]"]
    S6 -- "Có (Line trắng nền đen)" --> S8["s[i] = !black_s[i]"]
    S7 --> S9["Đếm số mắt kích hoạt active_count (0..5) & đóng gói bitmask"]
    S8 --> S9
    S9 --> S10["Trả về cấu trúc LineSensorData cho bộ điều khiển"]
```

### **c) Đoạn mã xử lý cảm biến thực tế của đội (`src/line_sensor.cpp` & `src/controller.cpp`)**

```cpp
// Đọc và chuẩn hóa 5 mắt dò line + SLP + NEAR (src/line_sensor.cpp)
LineSensorData line_sensor_read(bool color_inverted) {
    LineSensorData data{};
    for (uint8_t i = 0; i < 5U; ++i) {
        const bool raw_v = (digitalRead(LINE_PINS[i]) == HIGH);
        const bool black = g_cfg.line_active_high ? raw_v : !raw_v; // Mặc định LOW = vạch đen
        data.raw_s[i]    = raw_v;
        data.black_s[i]  = black;
    }
    const bool slp_raw  = (digitalRead(PIN_LINE_SLP) == HIGH);
    const bool near_raw = (digitalRead(PIN_LINE_NEAR) == HIGH);
    data.slp_triggered  = g_cfg.slp_active_high  ? slp_raw  : !slp_raw;
    data.near_triggered = g_cfg.near_active_high ? near_raw : !near_raw;

    data.active_count = 0U;
    for (uint8_t i = 0; i < 5U; ++i) {
        const bool active = color_inverted ? !data.black_s[i] : data.black_s[i];
        data.s[i] = active;
        if (active) {
            data.norm_bits |= static_cast<uint8_t>(1U << i);
            ++data.active_count;
        }
    }
    return data;
}

// Nhận diện mẫu đảo màu nền: vạch 0 nằm kẹp giữa hai bên là 1, ví dụ 11011, 10011 (src/controller.cpp)
bool is_inverted_pattern(const bool s[5]) {
    for (uint8_t i = 0; i < 3U; ++i) {
        if (!s[i]) continue;
        for (uint8_t j = i + 1U; j < 4U; ++j) {
            if (s[j]) continue;
            for (uint8_t k = j + 1U; k < 5U; ++k) {
                if (s[k]) return true;
            }
        }
    }
    return false;
}
```

---

## ***3.3. Điều khiển chuyển động***

### **a) Thuật toán xác định độ lệch line và bộ điều khiển PID vi sai**
1. **Tính sai số vị trí trung bình trọng số (`error`):**
   Năm mắt cảm biến từ trái sang phải (`S1..S5`) được gán mảng trọng số đối xứng `LINE_WEIGHTS = {-2.0, -1.0, 0.0, +1.0, +2.0}`. Khi có từ `1` đến `4` mắt bắt được line:
   $$e(k) = \frac{\sum_{i=0}^{4} s_i \cdot w_i}{\sum_{i=0}^{4} s_i}$$
   - `e(k) = 0.0`: Robot nằm chính tâm vạch line (`00100`).
   - `e(k) < 0` (ví dụ `-0.5`, `-1.0`, `-2.0`): Vạch line nằm lệch sang **bên trái** tâm xe -> cần giảm tốc bánh trái, tăng tốc bánh phải.
   - `e(k) > 0` (ví dụ `+0.5`, `+1.0`, `+2.0`): Vạch line nằm lệch sang **bên phải** tâm xe -> cần tăng tốc bánh trái, giảm tốc bánh phải.
   Nhờ lấy trung bình khi 2 mắt kề nhau cùng sáng (`01100` cho `-0.5`, `00110` cho `+0.5`), độ phân giải vị trí tăng gấp đôi từ 5 mức lên **9 mức rời rạc** trên dải `[-2.0, +2.0]`.

2. **Luật điều khiển PID rời rạc (chuẩn hóa theo chu kỳ `5 ms`):**
   $$u(k) = K_p \cdot e(k) + K_i \cdot I(k) + K_d \cdot \frac{e(k) - e(k-1)}{\Delta t_{\text{norm}}}$$
   - **Chống giật đạo hàm (`Derivative Kick Prevention`):** Ở chu kỳ đầu tiên khi mới xuất phát hoặc vừa bắt lại line từ trạng thái đứt nét/quay tìm line (`reacquired == true`), chương trình gán `s_prev_error = error` để thành phần `D` không sinh xung nhọn làm văng đầu xe.
   - **Chống bão hòa tích phân (`Anti-windup`):** Tổng tích phân `s_integral` được kẹp cứng trong ngưỡng `[-50.0, +50.0]`.
   - **Phối hợp tốc độ hai bánh vi sai:**
     $$\text{PWM}_L = \text{BasePWM} + u(k), \qquad \text{PWM}_R = \text{BasePWM} - u(k)$$
   - **Xung PWM phần cứng `20 kHz` & bảo vệ động cơ:** Xung điều khiển được ghi trực tiếp vào thanh ghi `TIM4->CCR1` (`PB6`) và `TIM4->CCR2` (`PB7`) với độ phân giải `3600` mức (`72 MHz / 20 kHz`), triệt tiêu tiếng rít cuộn dây và giới hạn trần `pwm_max_percent = 78%` để bảo vệ động cơ DC 6V khi cấp nguồn từ pin LiPo 2S (`7.4V–8.4V`).

### **b) Bảng tham số điều khiển chính và cách lựa chọn**

| Tham số | Giá trị mặc định | Ý nghĩa và phương pháp lựa chọn thực nghiệm |
| :--- | :---: | :--- |
| `CONTROL_PERIOD_MS` | `5 ms` (`200 Hz`) | Nhanh gấp >10 lần hằng số thời gian cơ học của động cơ giảm tốc, đảm bảo phản ứng tức thời khi vào cua |
| `PWM_FREQ_HZ` | `20000 Hz` | Tần số băm xung cầu H TB6612FNG nằm ngoài ngưỡng nghe của tai người, dòng qua động cơ phẳng và mượt |
| `pwm_max_percent` | `78.0 %` | Giới hạn điện áp trung bình ~6.0V trên động cơ 6V khi pin 2S đầy (~7.7V–8.0V) |
| `base_pwm` | `35.0 %` | Tốc độ nền ổn định để robot bám kịp cua gắt và phanh dừng chính xác trước vật cản/vạch đích |
| `kp` | `18.0` | Tăng dần từ `0` trên đường cong cho tới khi xe bám tâm nhạy; ở `error = ±2.0`, `P = ±36%` vừa đủ đảo mô-men bánh trong cua |
| `ki` | `0.0` | Giữ bằng `0` ở cấu hình cơ bản vì hệ vi sai đối xứng không có sai số xác lập lớn, tránh tích lũy gây vọt lố sau cua |
| `kd` | `4.5` | Thêm thành phần vi phân để dập tắt dao động lắc qua lại quanh tâm line khi thoát cua tốc độ cao |

### **c) Lưu đồ thuật toán điều khiển chuyển động**

```mermaid
flowchart TD
    M0["Nhận dữ liệu cảm biến hợp lệ (1 <= active_count <= 4)"] --> M1["Tính sai số trọng số: error = sum(s[i]*w[i]) / active_count"]
    M1 --> M2{"Chu kỳ đầu tiên hoặc vừa bắt lại line (reacquired)?"}
    M2 -- "Có" --> M3["Gán prev_error = error (Chống giật khâu D)"]
    M2 -- "Không" --> M4["Chuẩn hóa thời gian lấy mẫu: dt_norm = dt_ms / 5.0"]
    M3 --> M4
    M4 --> M5["Cập nhật tích phân I += error * dt_norm & kẹp ngưỡng [-50, +50]"]
    M5 --> M6["Tính đạo hàm D = (error - prev_error) / dt_norm; lưu prev_error = error"]
    M6 --> M7["Tính đầu ra PID: pid_out = Kp*error + Ki*I + Kd*D"]
    M7 --> M8["Tính tốc độ 2 kênh: Left = BasePWM + pid_out | Right = BasePWM - pid_out"]
    M8 --> M9["Kẹp giới hạn an toàn [-78%, +78%] & xét cờ đảo chiều động cơ"]
    M9 --> M10["Cập nhật chân chiều AIN1/2, BIN1/2 & thanh ghi TIM4->CCR1/CCR2 (20 kHz)"]
```

### **d) Đoạn mã điều khiển chuyển động của đội (`src/controller.cpp`)**

```cpp
// Tính sai số vị trí trọng số và cập nhật PID vi sai (src/controller.cpp)
float weighted_sum = 0.0f;
for (uint8_t i = 0; i < 5U; ++i) {
    if (sen.s[i]) {
        weighted_sum += LINE_WEIGHTS[i]; // {-2.0f, -1.0f, 0.0f, +1.0f, +2.0f}
    }
}
const float error = weighted_sum / static_cast<float>(sen.active_count);

if (s_first_follow_cycle || reacquired) {
    s_prev_error         = error;
    s_first_follow_cycle = false;
}

const float dt_norm = (dt_ms > 0U)
                          ? (static_cast<float>(dt_ms) / static_cast<float>(CONTROL_PERIOD_MS))
                          : 1.0f;

s_integral = constrain(s_integral + error * dt_norm, -50.0f, 50.0f);
const float derivative = (error - s_prev_error) / dt_norm;
s_prev_error           = error;
s_last_error           = error;

const float pid_out = (g_cfg.kp * error) + (g_cfg.ki * s_integral) + (g_cfg.kd * derivative);
motor_set_pwm(g_cfg.base_pwm + pid_out, g_cfg.base_pwm - pid_out);
```

---

## ***3.4. Nhận diện thử thách và dừng robot***

Chương trình triển khai máy trạng thái hữu hạn (**FSM gồm 10 trạng thái**) để xử lý đầy đủ các thử thách trên sa bàn HRC 2026 và đảm bảo dừng robot an toàn tuyệt đối bằng phanh điện tử ngắn mạch (`motor_brake()`: kéo `IN1 = HIGH, IN2 = HIGH, PWM = 100%` trên TB6612FNG):

| Trạng thái | Điều kiện kích hoạt / chuyển vào | Hành vi xử lý của Robot |
| :--- | :--- | :--- |
| `STATE_IDLE` | Khởi động nguồn, nhấn nút `PA2` dừng, hoặc lệnh `stop` | Thả trôi động cơ, ngắt `STBY = LOW`, LED `PC13` nháy nhịp `1 Hz` |
| `STATE_FOLLOW` | Bắt đầu chạy và có `1..4` mắt nhận line đen nền trắng | Bám line bằng bộ điều khiển PID vi sai `200 Hz`, LED `PC13` sáng liên tục |
| `STATE_INVERTED_FOLLOW` | Xuất hiện mẫu đảo màu (`11011`, `10011`...) liên tiếp `4` chu kỳ (`20 ms`) | Đảo logic đọc mắt đọc (`color_inverted = true`), bám line trắng trên nền đen bằng PID |
| `STATE_CROSS_OR_FINISH` | Cả 5 mắt cùng nhận line (`11111`, `active_count == 5`) | Giữ thẳng hai bánh ở `base_pwm` để vượt ngã tư vuông góc mà không bị đánh lái lệch |
| `STATE_STOP_FINISH` | Trạng thái `11111` duy trì liên tục **>= `250 ms`** (`finish_hold_ms`) | Nhận diện đã vào **vùng đích**, kích hoạt **Short-Brake** dừng hẳn xe tại đích |
| `STATE_GAP_HOLD` | Mất cả 5 mắt (`00000`) khi trước đó xe đang đi gần tâm (`\|last_error\| < 1.2`) | Giữ hướng lái nhẹ (`bias = 2 * last_error`) trong tối đa **`180 ms`** để băng qua **vạch đứt nét** |
| `STATE_SEARCH_LEFT` / `RIGHT` | Mất line (`00000`) khi đang ở rìa cua (`\|last_error\| >= 1.2`) hoặc quá `180 ms` đứt nét | Quay gắt tại chỗ (`+base_pwm` / `-0.8 * base_pwm`) về phía thấy line cuối cùng để bắt lại **cua gắt 90°** |
| `STATE_STOP_LOST` | Tổng thời gian mất line (`00000`) vượt quá **`2000 ms`** (`search_timeout_ms`) | Phanh dừng an toàn trước giới hạn 3 giây của thể lệ để tránh chạy tự do ra ngoài sa bàn |
| `STATE_OBSTACLE_STOP` | Cảm biến vật cản `NEAR` hoặc công tắc va chạm `SLP` kích hoạt (**ưu tiên số 1**) | Lập tức kích hoạt **Short-Brake** trong vòng `< 5 ms` để dừng khẩn cấp trước chướng ngại vật |

### **Lưu đồ chuyển trạng thái nhận diện thử thách và dừng robot**

```mermaid
stateDiagram-v2
    [*] --> STATE_IDLE
    STATE_IDLE --> STATE_FOLLOW : "Nhấn nút PA2 / mode run"

    STATE_FOLLOW --> STATE_OBSTACLE_STOP : "SLP=1 hoặc NEAR=1 (Ưu tiên 1)"
    STATE_INVERTED_FOLLOW --> STATE_OBSTACLE_STOP : "SLP=1 hoặc NEAR=1"
    STATE_CROSS_OR_FINISH --> STATE_OBSTACLE_STOP : "SLP=1 hoặc NEAR=1"
    STATE_GAP_HOLD --> STATE_OBSTACLE_STOP : "SLP=1 hoặc NEAR=1"
    STATE_SEARCH_LEFT --> STATE_OBSTACLE_STOP : "SLP=1 hoặc NEAR=1"
    STATE_SEARCH_RIGHT --> STATE_OBSTACLE_STOP : "SLP=1 hoặc NEAR=1"

    STATE_FOLLOW --> STATE_INVERTED_FOLLOW : "Mẫu đảo màu >= 4 chu kỳ (20 ms)"
    STATE_INVERTED_FOLLOW --> STATE_FOLLOW : "Mẫu đảo màu >= 4 chu kỳ (20 ms)"

    STATE_FOLLOW --> STATE_CROSS_OR_FINISH : "5 mắt (11111)"
    STATE_INVERTED_FOLLOW --> STATE_CROSS_OR_FINISH : "5 mắt (11111)"
    STATE_CROSS_OR_FINISH --> STATE_FOLLOW : "Thoát ngã tư (< 250 ms)"
    STATE_CROSS_OR_FINISH --> STATE_STOP_FINISH : "Giữ 11111 >= 250 ms (Phanh dừng tại đích)"

    STATE_FOLLOW --> STATE_GAP_HOLD : "00000 & |last_err| < 1.2 (Đứt nét)"
    STATE_FOLLOW --> STATE_SEARCH_LEFT : "00000 & last_err <= -1.2 (Cua gắt trái)"
    STATE_FOLLOW --> STATE_SEARCH_RIGHT : "00000 & last_err >= +1.2 (Cua gắt phải)"

    STATE_GAP_HOLD --> STATE_FOLLOW : "Thấy lại line (< 180 ms)"
    STATE_GAP_HOLD --> STATE_SEARCH_LEFT : "Quá 180 ms & last_err <= 0"
    STATE_GAP_HOLD --> STATE_SEARCH_RIGHT : "Quá 180 ms & last_err > 0"

    STATE_SEARCH_LEFT --> STATE_FOLLOW : "Bắt lại được line"
    STATE_SEARCH_RIGHT --> STATE_FOLLOW : "Bắt lại được line"
    STATE_SEARCH_LEFT --> STATE_STOP_LOST : "Mất line >= 2000 ms (Phanh an toàn)"
    STATE_SEARCH_RIGHT --> STATE_STOP_LOST : "Mất line >= 2000 ms (Phanh an toàn)"
```

---

## ***3.5. Thư viện và mã tham khảo***

| Tên thư viện / Tài liệu | Nguồn GitHub | Phần sử dụng | Phần đội tự phát triển và chỉnh sửa |
| :--- | :--- | :--- | :--- |
| **Arduino Core STM32 (STM32duino)** | https://github.com/stm32duino/Arduino_Core_STM32 | Khởi tạo xung nhịp hệ thống `72 MHz`, hàm thời gian `millis()`, `micros()`, đọc/ghi GPIO cơ bản và giao tiếp `USART1 Serial` | Không dùng `analogWrite()` hay ngắt ngoài `attachInterrupt()`; đội tự viết cấu hình thanh ghi phần cứng trực tiếp cho `TIM4` (PWM `20 kHz`) và `TIM2`/`TIM3` (Encoder Mode 3 `x4` 16-bit) để tối ưu hiệu năng |
| **PlatformIO ST STM32 Platform** | https://github.com/platformio/platform-ststm32 | Công cụ biên dịch `arm-none-eabi-gcc` và giao thức nạp OpenOCD/ST-LINK cho board `bluepill_f103c8` | Chỉnh sửa `platformio.ini` tách 3 môi trường (`bluepill_f103c8`, `test_line`, `bluepill_swd_test`), cấu hình tốc độ nạp ổn định `adapter speed 240` và chẩn đoán chân trực tiếp qua bộ nhớ RAM SWD |
| **Pololu QTRSensors** *(Tham khảo thuật toán)* | https://github.com/pololu/qtr-sensors-arduino | Tham khảo ý tưởng tính vị trí vạch line bằng trung bình có trọng số trên mảng mắt hồng ngoại | Viết mới hoàn toàn `line_sensor.cpp` cho module số 9 chân BFD-1000 với trọng số đối xứng `[-2, -1, 0, +1, +2]`, bổ sung đảo cực tính mềm, phát hiện vùng đảo màu `is_inverted_pattern()` và bộ giả lập HIL `sim_scenarios.cpp` |
| **SparkFun TB6612FNG Library** *(Tham khảo logic cầu H)* | https://github.com/sparkfun/SparkFun_TB6612FNG_Arduino_Library | Tham khảo bảng sự thật điều khiển chiều `IN1/IN2`, chân `STBY` và cơ chế phanh ngắn mạch (`Short-Brake`) | Viết mới hoàn toàn `motor.cpp` điều khiển trực tiếp thanh ghi `TIM4->CCR1/CCR2`, thêm trần bảo vệ áp động cơ `pwm_max_percent = 78%`, cờ đảo chiều mềm từng kênh và bài test quay đúng 1 vòng bánh xe (`test_one_rev`) |

---

## ***3.6. Minh chứng chương trình***

### ***3.6.1. Ảnh minh chứng***

* Ảnh tổng thể robot (Các góc chụp khác nhau)  
* Ảnh quá trình thực hiện (lắp ráp, lập trình hoặc thử nghiệm: giao diện Antigravity IDE / PlatformIO biên dịch `SUCCESS`, kết quả quét sức khỏe 20 chân GPIO `BLUE PILL PIN HEALTH SCAN` qua ST-LINK/V2, kiểm thử cảm biến và động cơ)

\[Chèn ảnh hoặc liên kết Drive chứa ảnh minh chứng tại đây\]

### ***3.6.2. Video sản phẩm***

Khuyến nghị một video sản phẩm dài khoảng 2–4 phút, quay ngang 16:9 ở 1080p, 30 fps; nếu thiết bị hạn chế, ưu tiên hình rõ và tệp xem ổn định. Thời lượng này dành cho video nộp trước, không thay đổi thời lượng trình bày 03–05 phút theo thể lệ. Video cần có các thông tin sau:

* Giới thiệu thành viên đội (`newBt4pc0de`), bảng thi (`Sinh viên`)  
* Tổng thể robot, cảm biến BFD-1000, mạch công suất TB6612FNG, nguồn Pin + Buck 3.3V và vi điều khiển STM32F103C8T6 Blue Pill  
* Quá trình lắp ráp, kiểm thử từng khối và vận hành của đội

*Video có thể được sử dụng vào mục đích truyền thông.*

\[Chèn đường dẫn (link) video tại đây\]
