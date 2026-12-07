# TÓM TẮT TRÌNH BÀY NGẮN & PHỎNG VẤN PHẦN CỨNG — HRC 2026 (`newBt4pc0de`)

> **Tài liệu 1 trang để đọc nhanh trong 3 phút trước khi thuyết trình / phỏng vấn.**

---

## 1. Tổng quan hệ thống & Cơ chế hoạt động (Nói trong 30 giây)
- **4 khối phần cứng nối chung mass (`GND`)**:
  1. **Nguồn**: Pin LiPo 2S (`7.4V`) cấp động cơ + mạch hạ áp **Buck `5V`** cấp STM32 & cảm biến.
  2. **Điều khiển**: **STM32F103C8T6 Blue Pill** (`72 MHz`, `64 KiB Flash`).
  3. **Cảm biến**: Thanh 5 mắt hồng ngoại **BFD-1000** (`PB5, PB8, PB9, PB10, PB11`) cách trục bánh `13 cm`.
  4. **Truyền động**: Cầu H đôi **TB6612FNG** + **2 động cơ N20 có Encoder** (`808 xung/vòng`) + bánh `40 mm`.
- **Vòng lặp điều khiển `200 Hz` (`5 ms`)**: Đọc 5 mắt BFD-1000 & Encoder → **FSM + PID bám line** tính tốc độ mong muốn → **PI vòng kín 2 bánh** đồng bộ tốc độ trái/phải → xuất **PWM `20 kHz`** ra TB6612FNG (hoặc **Short-Brake** khi dừng).
- **Luồng 1 vòng sân**: Thoát thẳng ô Start (`55 mm` xuyên viền) → bám line qua 6 cua `R80`, cung `R500`, ưu tiên đi thẳng qua ngã 3 (`Peek-Ahead 25 mm`), xoay góc 90° có phanh hãm `30 ms` → vào ô Finish tiến thẳng `220 mm` bằng Encoder rồi phanh cứng giữa ô `300 × 300 mm`.

---

## 2. Tại sao chọn từng linh kiện? (Trả lời nhanh BGK)
| Linh kiện | Tác dụng | Lý do chọn |
|---|---|---|
| **STM32F103C8T6** | Não bộ đọc cảm biến, chạy PID & xuất PWM | Nhanh hơn Arduino (`72 MHz` vs `16 MHz`), có **Timer phần cứng đọc Encoder** không mất xung, chân `PB5/8/9/10/11` chịu được `5V`. |
| **TB6612FNG** | IC cầu H đôi khuếch đại dòng cho 2 động cơ | Hơn **L298N**: dùng MOSFET nên **ít nóng, ít sụt áp**, siêu nhỏ gọn, chạy êm `20 kHz`, có sẵn **Short-Brake** & chống trùng dẫn (tốt hơn tự lắp cầu H rời). |
| **N20 + Encoder (`808` xung)** | Tạo lực kéo + đo tốc độ thật & quãng đường (`mm`) | Nhỏ nhẹ; Encoder `x4` (`A/B` lệch `90°`) biết cả tốc độ & chiều quay → giữ 2 bánh cân bằng, không phụ thuộc sụt áp pin. |
| **BFD-1000 (5 mắt)** | Phát/thu IR phân biệt vạch đen & nền trắng | 5 mắt phân biệt tốt cua gắt `R80`, góc 90°, ngã 3 & ô đích; có sẵn LED báo & biến trở chỉnh ngưỡng. |
| **Pin LiPo 2S (`7.4V`) + Buck `5V`** | Cấp nguồn động cơ (`7.4V`, cap PWM `78% ≈ 6V`) & hạ áp `5V` | Đủ áp đầu vào cho Buck `5V` (hiệu suất `85–90%`, mát hơn `7805`), dòng xả cao không sụt áp reset chip, nhẹ giảm quán tính. |
| **Buck có bảo vệ không?** | Có giới hạn dòng & quá nhiệt trong IC | **KHÔNG** chống ngược cực & **KHÔNG** chống quá áp khi vặn biến trở → phải đo cố định `5.0V` trước khi cắm tải (hoặc thêm diode/Buck cố định). |

---

## 3. Thông số cơ khí & Cua quay
- **Bánh `D = 40 mm`** (`125.7 mm/vòng`, `0.155 mm/xung`) | **Trục 2 bánh `W = 135 mm`** | **Bề rộng xe `165 mm`** | **Chiều dài `205 mm`** | **Tay đòn cảm biến `L = 130 mm`**.
- **Góc quay từ Encoder**: $\Delta\theta\ (\text{độ}) = \frac{d_R - d_L}{135} \times \frac{180}{\pi}$ (quay `90°` tại chỗ ≈ `106 mm` ≈ `680` xung mỗi bánh).
- **Cua `R80`**: Bánh trong bán kính `12.5 mm`, bánh ngoài `147.5 mm` → cần giảm tốc nền & chặn đảo bánh trong `-5%`.

---

## 4. Câu chuyện thực tế: Gặp lỗi → Fix cùng AI (Điểm cộng lớn nhất!)
1. **Cơ khí & Hàn**: Khung in 3D lệch kích thước, gá N20 lệch ren; chọn nhầm thiếc hàn kém làm lỏng/bung dây tín hiệu.
2. **2 cú sốc điện & bốc khói**: Hàn chết STM32 + quên cố định áp Buck trước khi cắm làm cháy mạch 128 KB; lần 2 cắm ngược cực → bài học dùng **header cắm rút**, đo cố định Buck `5.0V`, và tối ưu code xuống `~41 KB` cho chip thay thế `64 KiB`.
3. **Debug không có USB-TTL**: Tự viết **SWD Live Terminal** & **Hộp đen hành trình (`125s`)** đọc thẳng RAM/Flash qua chính mạch nạp ST-LINK → quét 150 mẫu `GPIOB->IDR` ở 21 Hz bắt tận tay lỗi ngược cực cảm biến + lỏng dây.
4. **Sân giấy bóng & ánh đèn**: Đèn chiếu xiên làm lóa mắt ngoài `S5` → **làm váy che sáng bằng băng dính đen** quây quanh thanh BFD-1000 cách sân `3–5 mm`, đồng thời dùng hộp đen đọc log thực tế (`4524 mm` trên `R500`) để chốt mốc dừng đích chính xác!
