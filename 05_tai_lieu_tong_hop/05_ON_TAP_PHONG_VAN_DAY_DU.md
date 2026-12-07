# Bộ Câu Hỏi & Trả Lời Phỏng Vấn Phần Cứng — HRC 2026 (newBt4pc0de)

> **Cách trả lời ăn điểm với BGK**: Trả lời theo cấu trúc **3 ý ngắn** cho mọi câu hỏi:
> **(1) Nó làm nhiệm vụ gì → (2) Tại sao chọn nó thay vì phương án khác → (3) Kinh nghiệm thực tế nhóm đã áp dụng.**

---

## 0. Câu mở đầu: "Em hãy khái quát tổng quan hệ thống phần cứng của xe?"
**Trả lời mẫu (20 giây):**
> "Hệ thống phần cứng của xe em gồm **4 khối chính** nối chung mass (`GND`):
> 1. **Khối nguồn**: Pin LiPo 2S (`7.4V`) cấp trực tiếp cho mạch công suất động cơ, và đi qua mạch hạ áp **Buck `5V`** để cấp nguồn ổn định cho vi điều khiển & cảm biến.
> 2. **Khối điều khiển trung tâm**: Vi điều khiển **STM32F103C8T6 (Blue Pill)** xử lý vòng lặp `200 Hz` (5 ms/lần).
> 3. **Khối cảm biến**: Thanh 5 mắt hồng ngoại **BFD-1000** đặt phía trước trục bánh `13 cm` để đọc vạch đen.
> 4. **Khối truyền động**: Driver **TB6612FNG** điều khiển **2 động cơ N20 có Encoder** gắn bánh đường kính `40 mm`."

---

## 1. Vi điều khiển — STM32F103C8T6 (Blue Pill)
- **Hỏi: Cái này để làm gì?**
  - Là **bộ não trung tâm** đọc tín hiệu từ 5 mắt cảm biến + xung Encoder 2 bánh, chạy thuật toán PID và xuất xung PWM điều khiển tốc độ/hướng quay 2 động cơ.
- **Hỏi: Tại sao chọn STM32 Blue Pill mà không dùng Arduino Uno/Nano?**
  1. **Tốc độ xử lý cao hơn nhiều**: STM32 chạy `72 MHz` (32-bit) so với Arduino `16 MHz` (8-bit) → chạy vòng điều khiển `200 Hz` (5 ms) rất mượt, không bị trễ khi vào cua.
  2. **Có Timer phần cứng đọc Encoder (Hardware Encoder Interface)**: `TIM2` và `TIM3` tự đếm xung 2 động cơ bằng phần cứng (không tốn CPU, không bị mất xung khi xe chạy nhanh), trong khi Arduino phải dùng ngắt mềm rất dễ mất xung.
  3. **Nhỏ gọn, giá rẻ** và có chân `5V-tolerant` (`PB5, PB8, PB9, PB10, PB11`) nhận trực tiếp tín hiệu `5V` từ thanh BFD-1000 an toàn.
  4. **Thực tế dự án**: Dù bản thay thế chỉ có `64 KiB Flash`, nhóm đã tối ưu code gọn xuống `~39 KB (60%)`.

---

## 2. Mạch cầu H điều khiển động cơ — TB6612FNG
- **Hỏi: TB6612FNG có tác dụng gì?**
  - Vi điều khiển STM32 chỉ xuất được dòng rất nhỏ (`~20 mA`, `3.3V`), không thể kéo trực tiếp động cơ. **TB6612FNG** đóng vai trò khuếch đại công suất: nhận lệnh PWM + chiều quay từ STM32 (`3.3V`) để đóng cắt nguồn `7.4V` cho 2 động cơ quay tiến/lùi, và hỗ trợ **phanh ngắn mạch (Short-Brake)** giúp xe dừng dứt khoát.
- **Hỏi: Tại sao chọn TB6612FNG thay vì L298N?**
  1. **Hiệu suất cao hơn, ít nóng, ít sụt áp**: TB6612FNG dùng MOSFET nên sụt áp rất thấp; còn L298N dùng BJT sụt mất `1.5–2V` và tỏa nhiệt lớn.
  2. **Kích thước siêu nhỏ gọn & nhẹ**: Phù hợp khung xe nhỏ `16.5 cm`, giảm quán tính khi vào cua gắt `R80`.
  3. **Chịu được PWM tần số cao (`20 kHz`)**: Động cơ chạy êm, không kêu rít.

---

## 3. Động cơ DC N20 có Encoder & Bánh xe 40 mm
- **Hỏi: Tại sao chọn động cơ N20 và Encoder để làm gì?**
  - **Động cơ N20**: Nhỏ gọn, nhẹ, mô-men xoắn tốt nhờ hộp giảm tốc kim loại, phù hợp xe dò line cỡ nhỏ.
  - **Tác dụng của Encoder** (đo thực tế `808 xung / 1 vòng bánh`):
    1. **Đo tốc độ thực tế (RPM)** của từng bánh để chạy **PID vòng kín 2 bánh** → giúp 2 bánh quay đều nhau, xe đi thẳng chuẩn và không bị lệch khi pin sụt áp.
    2. **Đo chính xác quãng đường (`mm`) & góc quay**: Giúp xe biết chính xác đã đi qua khe đứt nét (`85 mm`), đi xuyên viền ô Start (`55 mm`), hay đã chạy hết vòng để mở khóa dừng đích — chính xác hơn nhiều so với đếm thời gian (`delay`).
- **Hỏi: Tại sao chọn bánh đường kính `40 mm`?**
  - Kích thước cân bằng giữa tốc độ và lực kéo, đủ độ bám sân mà không làm trọng tâm xe quá cao.

---

## 4. Thanh cảm biến 5 mắt hồng ngoại — BFD-1000
- **Hỏi: BFD-1000 hoạt động thế nào & có tác dụng gì?**
  - Gồm **5 mắt thu-phát hồng ngoại (`S1..S5`)** tích hợp sẵn mạch so sánh + biến trở chỉnh ngưỡng + đèn LED báo trạng thái từng mắt.
  - Nguyên lý: Mặt trắng phản xạ tia hồng ngoại mạnh, vạch đen hấp thụ tia hồng ngoại → xuất tín hiệu số `0/1` về STM32 để tính độ lệch tâm đường line.
- **Hỏi: Tại sao chọn 5 mắt (không dùng 3 mắt)?**
  - 3 mắt chỉ biết lệch trái/phải cơ bản; **5 mắt** giúp phân biệt rõ hơn giữa **lệch nhẹ (`S2/S4`)**, **cua gắt (`S1/S5`)**, **góc vuông 90° (`00111`)**, **ngã 3**, và **vạch ngang ô Start/Finish (`11111`)**.
- **Hỏi: Tại sao đặt thanh cảm biến cách trục bánh `13 cm`?**
  - Đặt xa về phía trước giúp xe **nhìn thấy góc cua sớm hơn** để kịp phản ứng, nhưng cũng cần giảm tốc/giới hạn lực đảo bánh để đầu xe không bị văng khi xoay nhanh.

---

## 5. Khối Nguồn — Pin LiPo 2S (7.4V) + Mạch hạ áp Buck 5V
- **Hỏi: Tác dụng của từng phần trong khối nguồn?**
  - **Pin LiPo 2S (`7.4V` danh định, `8.4V` đầy)**: Dòng xả cao, nhẹ, cấp trực tiếp vào chân `VM` của TB6612FNG cho động cơ (trong firmware giới hạn PWM tối đa `78%` để điện áp trung bình lên động cơ khoảng `~6V`, bảo vệ động cơ).
  - **Mạch hạ áp Buck `5V`**: Hạ từ `7.4V` xuống `5.0V` ổn định với hiệu suất cao, ít nóng (hơn mạch tuyến tính 7805) để cấp cho thanh cảm biến BFD-1000 và chân `5V` của Blue Pill (sau đó LDO trên Blue Pill hạ xuống `3.3V` cho chip & Encoder).
  - **Nối chung `GND`**: Toàn bộ Pin, Buck, TB6612, Blue Pill, BFD-1000, Encoder bắt buộc chung `GND` để có cùng mức điện áp chuẩn (`0V`) khi đọc tín hiệu số.

---

## 6. Cổng nạp & Debug — ST-LINK/V2 (SWD)
- **Hỏi: ST-LINK dùng để làm gì?**
  - Dùng giao thức **SWD (chỉ 2 dây tín hiệu `SWDIO`, `SWCLK`)** để nạp chương trình vào STM32.
  - **Điểm sáng tạo của nhóm**: Vì không có mạch USB-TTL riêng và cổng USB của Blue Pill hay lỗi, nhóm viết tool Python đọc/ghi trực tiếp RAM qua ST-LINK để xem cảm biến và chỉnh thông số PID trực tiếp mà không cần nạp lại code.

---

## 7. 3 câu hỏi "thực chiến" BGK rất hay hỏi người làm Phần cứng
1. **"Trong quá trình làm phần cứng, em gặp sự cố nào nặng nhất và xử lý ra sao?"**
   - *Trả lời thật & có bài học*:
     - Lần 1: Hàn chết STM32 lên bo và quên chỉnh cố định điện áp Buck trước khi cấp nguồn → quá áp làm cháy mạch. **Khắc phục**: Dùng **header cắm rút** cho MCU và luôn đo đồng hồ cố định Buck `5.0V` trước khi cắm tải.
     - Lần 2: Cắm ngược cực nguồn + dùng thiếc hàn kém làm lỏng mối hàn dây tín hiệu. **Khắc phục**: Đổi loại thiếc hàn tốt, kiểm tra thông mạch/`GND` chung trước khi bật nguồn.
2. **"Khi chạy trên sân giấy bóng có ánh đèn mạnh, cảm biến bị nhiễu thì phần cứng xử lý thế nào?"**
   - Mắt ngoài `S5` bị lóa do ánh sáng xiên + phản xạ giấy bóng → **dán váy che sáng màu đen** quây quanh thanh BFD-1000 cách mặt sân `3–5 mm`, hạ thấp thanh cảm biến (`8–10 mm`) và chỉnh lại biến trở xanh ngay dưới ánh đèn sân thật.
3. **"Tại sao lại cấp `3.3V` cho Encoder thay vì `5V`?"**
   - Vì chân `PA0, PA1, PA6, PA7` trên STM32F103 là chân **không chịu áp 5V** (chỉ chịu `3.3V`), cấp `3.3V` cho Encoder giúp bảo vệ an toàn tuyệt đối cho chip STM32.

---

## 8. Kiến thức nền tảng Phần cứng BGK rất hay hỏi sâu thêm

### A. PWM (`20 kHz`), Cầu H & Phanh ngắn mạch (Short-Brake)
- **PWM là gì?**: Bật/tắt nguồn rất nhanh theo tỉ lệ thời gian bật (**Duty Cycle `%`**) để thay đổi **điện áp trung bình** cấp cho động cơ.
  - Ví dụ thực tế xe em: Pin LiPo 2S (`7.4–8.4V`), giới hạn PWM tối đa `78%` → điện áp trung bình cấp động cơ khoảng `~6V` đúng định mức động cơ N20.
- **Tại sao chọn tần số `20 kHz`?** Tai người nghe đến ~`20 kHz`; chọn `20 kHz` giúp động cơ chạy **êm, không kêu rít** mà tổn hao đóng cắt MOSFET trên TB6612 vẫn thấp.
- **Khác nhau giữa thả trôi (Coast) và Phanh ngắn mạch (Short-Brake)**:
  - **Coast (`IN1=0, IN2=0`)**: Ngắt động cơ, xe trôi tự do theo quán tính.
  - **Short-Brake (`IN1=1, IN2=1`)**: Nối tắt 2 đầu cuộn dây động cơ → sức điện động cảm ứng tạo dòng hãm ngược giúp **phanh đứng xe ngay lập tức** (rất quan trọng khi dừng trong ô Finish hoặc hãm quán tính lúc bắt lại line!).

### B. Encoder 2 kênh A/B (Quadrature) & Chế độ `x4`
- **Tại sao cần 2 kênh `A` và `B` lệch pha `90°`?**
  - 1 kênh chỉ biết tốc độ, không biết tiến hay lùi.
  - 2 kênh lệch pha `90°` giúp Timer phần cứng (`TIM2`, `TIM3`) nhận biết ngay **chiều quay** (`A` dẫn trước `B` = tiến, `B` dẫn trước `A` = lùi).
- **Chế độ `x4` là gì?** Đếm cả **cạnh lên và cạnh xuống** của cả 2 kênh `A` và `B` → tăng độ phân giải lên **gấp 4 lần** (`808 xung / vòng`, tương đương `125.7 / 808 ≈ 0.155 mm / xung`).

### C. Điện trở kéo lên (`INPUT_PULLUP`) & Chân chịu áp `5V` (`FT`)
- **`INPUT_PULLUP` để làm gì?** Kéo sẵn mức logic của chân ngõ vào lên `HIGH (1)` qua điện trở nội khi không có tín hiệu kéo xuống, tránh tình trạng chân bị **"thả nổi" (floating)** nhảy loạn `0/1` do nhiễu điện từ.
  - *Ví dụ thực tế*: Khi dây cảm biến bị lỏng/đứt, `INPUT_PULLUP` giữ chân ở mức `1` ổn định — nhờ đó khi quét 20 Hz thấy chân đứng im `1` là biết ngay đứt/lỏng dây!
- **Chân `5V-tolerant (FT)` vs `3.3V-only` trên STM32F103**:
  - `PB5, PB8, PB9, PB10, PB11` là chân **`FT`** (chịu được tín hiệu logic `5V`) → đấu trực tiếp tín hiệu ra `5V` từ thanh BFD-1000 an toàn.
  - `PA0, PA1, PA6, PA7` là chân **`3.3V-only`** → phải cấp nguồn `3.3V` cho Encoder để không làm hỏng chân chip.

### D. Nguồn Buck (Switching) vs Tuyến tính (LDO/7805) & Common Ground (`GND`)
- **Tại sao dùng mạch hạ áp Buck thay vì IC 7805?**
  - 7805 (tuyến tính) đốt phần điện áp dư `(7.4V - 5V) × I` thành **nhiệt**, gây nóng và hao pin.
  - Mạch **Buck (switching)** dùng cuộn cảm + MOSFET đóng cắt nên hiệu suất đạt `85–90%`, mát và tiết kiệm pin hơn hẳn.
- **Tại sao bắt buộc nối chung `GND` (Common Ground)?**
  - Mọi mức logic `0V / 3.3V / 5V` đều đo tương đối so với mốc `0V (GND)`. Nếu cảm biến và STM32 không nối chung `GND`, mạch BFD-1000 vẫn sáng đèn bình thường nhưng STM32 không nhận được mức `0V` (đọc kẹt `11111`).
- **Quy tắc an toàn khi cắm ST-LINK chung với nguồn pin**: Khi bật công tắc nguồn Buck `5V` vào chân `5V` Blue Pill, **rút dây `3.3V` của ST-LINK** (chỉ giữ `SWDIO, SWCLK, GND`) để tránh 2 nguồn `3.3V` xung đột.

### E. Cơ khí & Chống nhiễu thực tế (EMI / Quang học)
- **Ảnh hưởng của hình học khung xe**:
  - **Bề rộng trục bánh (`135 mm`)**: Dùng để tính góc quay `yaw` từ hiệu quãng đường 2 bánh `(d_R - d_L) / 135`.
  - **Tay đòn cảm biến (`130 mm` trước trục bánh)**: Đặt xa giúp phát hiện góc cua sớm, nhưng khi xe xoay nhanh đầu cảm biến quét ngang nhanh hơn → cần giới hạn tốc độ xoay và dùng phanh hãm `30 ms` khi bắt lại line.
  - **Vùng chết động cơ (`Deadzone 15%`)**: Dưới `15%` PWM, lực mô-men chưa thắng được ma sát hộp số N20 nên bánh không quay → cần bù vùng chết + PID vòng kín 2 bánh.
- **Chống nhiễu quang học trên giấy bóng**: Mặt giấy bóng + ánh đèn chiếu xiên làm lóa mắt ngoài (`S5`) → **làm váy che sáng đen** quây quanh thanh BFD-1000 cách mặt sân `3–5 mm` và hạ cảm biến xuống `8–10 mm`.
