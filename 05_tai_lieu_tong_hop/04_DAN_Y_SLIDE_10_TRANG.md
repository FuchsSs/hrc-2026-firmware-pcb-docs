# Dàn ý Slide Thuyết trình — HRC 2026 (Đội newBt4pc0de)
> **Chủ đề kể chuyện**: *"Từ bốc khói, lệch ren, lỏng mối hàn đến chiếc xe dò line biết tự 'bắt bệnh' qua ST-LINK — Hành trình làm phần cứng thực chiến cùng AI."*
> **Tỉ lệ nội dung**: ~20% Thông số kỹ thuật (lướt gọn) | ~60% Câu chuyện gặp lỗi → phân tích → khắc phục | ~20% Quy trình debug & cộng tác Người–AI.

---

## Cấu trúc đề xuất: 10 Slide (6–8 phút)

### Slide 1: Mở đầu — Câu chuyện thật phía sau một chiếc Robot Dò Line
- **Tiêu đề**: Robot Dò Line Tự Hành — HRC 2026 (`newBt4pc0de`)
- **Câu mở hook**: *"Trên lý thuyết, robot dò line chỉ có 5 mắt cảm biến và 2 bánh xe. Nhưng thực tế, để nó chạy được và rẽ đúng góc, bọn mình đã phải trả giá bằng khói mạch, cả buổi hàn thiếc xấu và hàng trăm mẫu log debug."*

### Slide 2: Giới thiệu nhanh cấu hình & thông số xe (Lướt gọn 30–40s)
- **Phần cứng lõi**: STM32F103C8T6 Blue Pill (`72 MHz`, `64 KiB Flash`), driver `TB6612FNG`, 2 động cơ `N20` có encoder, thanh 5 mắt hồng ngoại `BFD-1000`, pin LiPo 2S (`7.4V`) + mạch hạ áp Buck `5V`.
- **Thông số thực đo**: Bánh `40 mm` | Bề rộng xe `16.5 cm` | Trục bánh → mắt cảm biến `13 cm` | `808 xung / 1 vòng bánh`.
- **Hình ảnh**: Chèn [so_do_dau_noi_bluepill.png](file:///home/fuchs/Documents/HRC_LINE_FOLLOWER/HRC_2026_Slide_Pack/02_Hinh_Anh_So_Do/so_do_dau_noi_bluepill.png) + 1 ảnh chụp thật chiếc xe.

### Slide 3: Chương 1 — Va vấp Cơ khí & Hàn mạch (Những lỗi "tưởng nhỏ mà đau")
1. **Khung in 3D không khớp**: In khung xong lắp linh kiện bị lệch kích thước; **gá động cơ N20 không khớp ren ốc** → phải căn chỉnh, chế lại phần gá cơ khí.
2. **Chọn nhầm thiếc hàn kém chất lượng**: Hàn cả buổi không bám thiếc, mối hàn xỉn và giòn.
3. **Hệ quả dây chuyền**: **Mối hàn dây bị lỏng và bung ra** trong quá trình chạy rung lắc → gây nhiễu và mất tín hiệu ở bước debug sau này.
- **Kinh nghiệm rút ra**: *Cơ khí phải đo kỹ lỗ ren/dung sai trước khi in 3D; đầu tư đúng loại thiếc hàn tốt ngay từ đầu tiết kiệm gấp 5 lần thời gian sửa lỗi vặt.*

### Slide 4: Chương 2 — 2 cú sốc điện & "Bốc khói" (Bài học xương máu về nguồn!)
- **Lần 1 — Cháy mạch STM32 (bốc khói)**:
  - **Sai lầm**: Hàn chết trực tiếp chip STM32 lên bo mạch (không dùng header cắm rút) + **quên cố định/chỉnh sẵn điện áp mạch Buck** trước khi nối vào STM32 → vừa cắm điện vừa vặn chỉnh Buck làm vọt áp, cháy luôn mạch STM32 đầu tiên!
- **Lần 2 — Cắm ngược cực nguồn**:
  - Sơ suất khi đấu nối pin/nguồn → tiếp tục hỏng phần cứng.
- **Xoay chuyển tình thế**:
  - Đổi sang mạch Blue Pill thay thế chỉ còn đúng **`64 KiB Flash`** (bản code cũ `~90 KB` không nạp được) → tối ưu biên dịch (`-Os`, bỏ `printf` float) nén gọn xuống **`36.8 KB` (56.2% Flash)**.
- **Kinh nghiệm rút ra**:
  1. *Luôn dùng header cắm rút cho MCU, không hàn chết lên bo.*
  2. *Luôn chỉnh & đo đồng hồ cố định điện áp Buck trước khi cắm tải.*
  3. *Kiểm tra cực tính `+/-` (hoặc thêm diode chống ngược cực) trước khi bật công tắc.*

### Slide 5: Chương 3 — Tại sao xe chạy không đúng kế hoạch & lao thẳng khi vào cua?
- **Vấn đề ban đầu**:
  - Đo thông số hình học & encoder chưa chuẩn → thuật toán tính sai quãng đường & góc quay.
  - Chưa hiệu chuẩn vùng chết động cơ & chưa tune lại PID cho đúng khung xe mới.
  - **Chạy quá nhanh** → với tay đòn cảm biến dài `13 cm`, xe lao qua đỉnh góc cua trước khi kịp phản xạ nên cứ **đi thẳng mất line**.
- **Cách xử lý & Kinh nghiệm học được**:
  - Viết bài test quay đúng **1 vòng từng bánh (`rl`/`rr`)** → đo thực tế chốt **`808 xung/vòng`** cho cả 2 bánh, bù vùng chết `15%`.
  - Nguyên tắc **"Chậm mà chắc"**: Hạ tốc độ chạy nền xuống `base_pwm = 10%` (~`23%` PWM thật), ổn định bám line trước rồi mới tăng tốc dần.
  - **Tính toán vào góc cua**: Bổ sung **Corner Hint Latch** (`120 mm` theo encoder) + ép trọng số góc (`±1.8 / ±2.0`) để khi gặp góc vuông `90°` (`11100`/`11110`) hoặc góc nhọn `60–80°` (`10100`), xe **bỏ qua `GAP_HOLD`** và xoay ngược bánh tại chỗ ngay!

### Slide 6: Chương 4 — Hành trình Debug thực chiến: Bắt tận tay lỗi "Xe chỉ chạy thẳng"
*(Slide điểm nhấn kỹ thuật cao nhất)*
- **Khó khăn**: Mạch Blue Pill lỗi trở USB (không mở được Serial USB), không có USB-TTL riêng → **tận dụng ngay mạch nạp ST-LINK/V2** viết công cụ `swd_terminal.py` đọc trực tiếp RAM STM32 theo thời gian thực!
- **Quy trình bắt bệnh 3 bước (không đoán mò)**:
  1. **Đọc telemetry live**: Thấy xe kẹt cứng ở `CROSS_CHK | RAW=11111 | S=11111` (tưởng 5 mắt đều đè vạch đen nên chạy thẳng!).
  2. **Quan sát hiện trường**: Thấy đèn LED đỏ trên thanh BFD-1000 **vẫn chớp sáng/tắt theo vạch đen** → loại trừ lỗi hỏng mắt.
  3. **Quét thanh ghi `GPIOB->IDR` ở 21.4 Hz (150 mẫu / 7 giây)**: Bắt ra **2 lỗi cùng lúc**:
     - **Ngược cực logic**: BFD-1000 xuất `1` = trắng, `0` = đen (`01111`/`11011`) → sửa `CAL_LINE_ACTIVE_HIGH = false`.
     - **Lỏng dây tín hiệu**: `PB8, PB10, PB11` đứng im `1` suốt 150 mẫu → kiểm tra cắm lại dây là ra ngay **`RAW=11011 → S=00100`**!

### Slide 7: Cách đội cộng tác với AI trong toàn bộ dự án (Human–AI Co-Engineering)
- **Không dùng AI kiểu "hỏi rồi copy-paste mù"**, mà chia vai rõ ràng theo quy trình kỹ thuật (**Spec Kit**: `Spec → Plan → Tasks → Test → Flash`):
  - **Con người (Nhóm làm thật)**: Thiết kế/gá cơ khí, hàn mạch, đo kích thước thực tế (`40 mm`, `13 cm`, `16.5 cm`), quan sát LED/hành vi xe trên sân, cắm dây và thử nghiệm thực địa.
  - **AI (Đồng đội kỹ sư phần mềm & debug)**: Phân tích log thời gian thực, viết tool `swd_terminal.py` + script quét thanh ghi GPIO 21 Hz, tối ưu bộ nhớ `64 KiB`, thiết kế máy trạng thái góc cua và tạo bộ test tự động (`7/7 PASSED`) trước khi nạp xuống mạch.

### Slide 8: Tổng hợp kết quả đạt được (Before → After)
| Hạng mục | Trước khi fix | Sau khi tối ưu & fix |
|---|---|---|
| Bộ nhớ Flash (Blue Pill 64 KiB) | Tràn `~90 KB` (lỗi nạp) | **`36,836 B` (56.2%)**, 0 lỗi/cảnh báo |
| Debug & Chỉnh thông số | Mù thông số (không có USB-TTL) | **SWD Live Terminal** chỉnh nóng `spd/kp/kd/piv/inv` |
| Cảm biến 5 mắt BFD-1000 | Kẹt `RAW=11111` (chỉ đi thẳng) | **`RAW=11011 → S=00100`** chính xác |
| Xử lý góc cua 90° & nhọn 60–80° | Đâm thẳng vào `GAP_HOLD` | **Corner Hint Latch + 7/7 Unit Tests PASSED** |

### Slide 9: Bài học đắt giá nhất & Hướng phát triển
- **4 nguyên tắc vàng nhóm rút ra cho các dự án robot sau**:
  1. *Phần cứng chuẩn trước khi đổ lỗi phần mềm* (thiếc hàn tốt, dùng header cắm rút, chỉnh Buck trước khi cấp tải, kiểm tra cực tính).
  2. *Chậm mà chắc — đo được mới chỉnh được* (đo đúng `808 xung/vòng`, đo hình học thật, hạ tốc độ để kiểm soát cua).
  3. *Debug bằng dữ liệu thực tế* (quét 150 mẫu thanh ghi mất 7 giây nhanh hơn hàng giờ sửa code mò).
  4. *Khai thác AI đúng cách*: Con người làm mắt-tay ngoài đời thực, AI làm công cụ đo đạc, kiến trúc và kiểm thử.
- **Bước tiếp theo**: Tinh chỉnh tăng tốc dần trên sa bàn thật, tích hợp thêm cảm biến vật cản ToF & chiến thuật lộ trình ngã tư.

### Slide 10: Cảm ơn & Q&A
- Ảnh nhóm + ảnh xe hoàn thiện + sẵn sàng trả lời câu hỏi BGK (có thể demo nhanh cửa sổ `swd_terminal.py` nếu được phép!).
