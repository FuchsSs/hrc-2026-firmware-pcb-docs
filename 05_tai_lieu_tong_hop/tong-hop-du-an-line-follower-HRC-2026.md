# Tổng hợp dự án robot dò line HRC 2026

Ngày cập nhật: 15/11/2026 (giờ Việt Nam).

Tài liệu tổng hợp cuộc trao đổi của Phúc với trợ lý: yêu cầu cuộc thi, phân tích thử thách, khảo sát dự án, định hướng phần cứng/phần mềm và các quyết định còn mở. Đây chưa phải hồ sơ thiết kế đã kiểm chứng hoặc danh sách mua linh kiện cuối cùng.

## 1. Mục tiêu và phương án hiện tại

### Mong muốn của Phúc

- Làm robot dò line theo yêu cầu HRC 2026, ưu tiên tốc độ nhưng phải hoàn thành hợp lệ.
- Sử dụng STM32; muốn có tài nguyên tính toán và ngoại vi để nâng cấp thuật toán.
- Giữ vi điều khiển ở dạng module/bo phát triển cắm lên PCB.
- Tận dụng module điều khiển động cơ và các linh kiện đã có.
- Ban đầu ưu tiên ít hàn; sau đó đã xác định sẵn sàng hàn và mua thêm nếu cần.
- Có thể kế thừa PCB cảm biến IR từ dự án công khai, sửa để phù hợp sân và tối ưu nhận diện.
- Muốn hiểu, tự thực hiện và kiểm thử từng khối của đồ án.

### Đề xuất tổng thể đang được ưu tiên

**Lavender 1.0 làm nguồn tham khảo phần cứng modular và PCB IR; Kwark làm nguồn tham khảo kiến trúc điều khiển có encoder; phát triển riêng lớp xử lý thử thách HRC.**

Đây là hướng đề xuất, chưa phải quyết định đóng băng sơ đồ hay chốt mã MCU. Không có dự án đã khảo sát nào được xác nhận đáp ứng nguyên bản tất cả thử thách HRC.

## 2. Tài liệu gốc

1. **HRC_2026_Workshop.pdf**: 44 trang PDF, nguồn chính về thể lệ và thử thách. Số trang trong tài liệu tổng hợp này là số trang PDF, vì số in trên một số slide không đồng nhất.
2. **Sổ tay kĩ thuật.pdf**: 23 trang, hướng dẫn cảm biến, nguồn, động cơ, điều khiển và kiểm thử. Tài liệu tự nêu rằng nhiều công thức, ví dụ và pseudocode là nội dung mở rộng giảng dạy, không phải kết quả thực nghiệm được xác nhận.
3. Hình “Hệ thống thử thách”: bám line, nút giao/đường cụt, đảo màu, khoảng mất line, tránh vật cản, gờ giảm tốc và dừng trong vùng đích.

Thông số dưới đây phản ánh bản tài liệu đã gửi, không khẳng định thay thế mọi cập nhật sau này của BTC.

## 3. Yêu cầu cuộc thi đã trích xuất

| Hạng mục | Yêu cầu | Trang PDF workshop |
|---|---|---|
| Kích thước | Dài × rộng không vượt 250 × 250 mm | 9 |
| Khối lượng | Không vượt 5 kg, gồm pin | 9 |
| Nguồn pin | Điện áp **trên nhãn** ≤ 12 V | 9 |
| Thiết bị, động cơ, camera | Không giới hạn theo bảng; robot vận hành tự động, qua kiểm tra an toàn | 9 |
| Line | Rộng 18 ± 2 mm; line đen, nền trắng | 11 |
| Mặt sân | Bạt in PVC không bóng | 11 |
| Cung tròn | Bán kính cong tối thiểu 100 mm | 11 |
| Góc nhọn | 60–80°; cần xác minh quy ước đo góc | 11 |
| Khoảng cách thử thách | Ghi “tối thiểu 480 ± 20 mm” | 11 |
| Lộ trình | Phải theo lộ trình quy định; khu vực không quy định mới được tìm đường ngắn nhất | 11 |
| Bám line | Bánh xe chạm đất; khoảng giữa hai bánh phải chứa toàn bộ bề rộng line | 12 |
| Mất line | Không thỏa định nghĩa bám line từ 3 giây trở lên, kể cả khi vượt vật cản | 12 |
| Vật nhỏ bên ngoài | Đặt cách đường khoảng 300 mm; va chạm bị trừ điểm | 12 |
| Ngõ cụt | Có thể tự quay lại và tiếp tục thi đấu | 12 |
| Đảo màu | Dài 350–500 mm; có thể trên đường thẳng hoặc cung tròn | 13 |
| Đoạn đứt line | Hiểu theo tiêu đề/hình là 50–70 mm; dòng mô tả bị ghi nhầm “khoảng đảo màu” | 13 |
| Vật cản | Trụ Ø20 × 50 mm hoặc hộp 20 × 20 × 50 mm; màu vàng/trắng; ít nhất một bên có thể vòng qua | 14 |
| Vị trí vật cản | Có thể đổi giữa các lượt | 14 |
| Gờ giảm tốc | 100 × 18 × 6 mm; ba gờ liên tiếp, khoảng cách 100 mm; quy cách có thể thay đổi sau BTC thử nghiệm | 15 |
| Đích | Ô 300 × 300 mm; xe dừng, toàn bộ hình chiếu trong ô | 16 |

### Cách xếp hạng và hệ quả

- Vòng loại: tối đa ba lượt trong tổng ba phút; lấy thời gian thành tích thấp nhất của lượt hợp lệ. Thành tích = thời gian thực tế − thưởng + phạt. Bảng sinh viên dùng 2–3 thử thách (trang 19).
- Chung kết: tối đa ba lượt trong tổng ba phút; bảng sinh viên dùng toàn bộ thử thách. Ưu tiên **nhiều lượt hợp lệ hơn**, rồi mới so tổng thời gian nếu cùng số lượt (trang 21–22).
- Vì vậy, mục tiêu tối ưu là thời gian hoàn thành với độ tin cậy cao; không chỉ tốc độ thẳng hoặc một lượt nhanh nhất.
- Mốc 3 giây là định nghĩa trong luật, **không phải thời gian chương trình được bỏ qua cảm biến**.

### Lịch trong bản workshop (trang 17)

| Mốc | Ngày năm 2026 |
|---|---|
| Workshop | 11/11 |
| Show-off | 29/11 |
| Công bố sa bàn vòng loại | 01/12 |
| Chạy thử vòng loại | 06/12 |
| Vòng loại | 13/12 |
| Công bố và chạy thử sa bàn chung kết | 20/12 |
| Chung kết | 27/12 |

## 4. Thử thách và hướng giải quyết

### 4.1. Line 16–20 mm và nền PVC

Khó khăn: line lọt giữa hai mắt nếu bố trí quá thưa; giá trị thay đổi theo ánh sáng, độ cao, sai số cảm biến; đo nhị phân làm mất thông tin mép line.

Hướng xử lý:

- Hiệu chuẩn riêng từng mắt trên vật liệu thực tế.
- Giữ dữ liệu analog và chuẩn hóa trước khi tính vị trí.
- Dịch line ngang qua mảng để kiểm tra vị trí ước lượng liên tục.
- Thử khoảng cách mắt, chiều rộng mảng, khoảng cách tới trục bánh và độ cao.
- Không mặc định nhiều mắt hơn sẽ tốt hơn.

### 4.2. Cua R = 100 mm và góc gãy

Gia tốc hướng tâm: `a = v²/R`. Với R = 0,1 m:

| v | a |
|---|---|
| 0,5 m/s | 2,5 m/s² |
| 1 m/s | 10 m/s² |
| 2 m/s | 40 m/s² |

Các số trên là phép tính minh họa, không phải tốc độ đã khuyến nghị cho xe. Tăng tốc gấp đôi đòi hỏi gia tốc hướng tâm gấp bốn.

Giải pháp: bánh bám tốt, trọng tâm thấp, giảm tốc vào cua, tăng tốc có giới hạn, encoder để điều khiển tốc độ hai bánh; trạng thái quay riêng khi góc gãy vượt khả năng bám thông thường.

Cần hỏi BTC góc 60–80° là góc trong hay góc đổi hướng. Nếu là góc trong, xe có thể cần đổi hướng 100–120°.

### 4.3. Nút giao và đường cụt

Một lần đọc nhiều mắt đen có thể là giao lộ, line rộng hoặc vùng đảo màu. Tất cả mắt trắng có thể là đường cụt, đoạn đứt hoặc xe trượt ra ngoài.

Giải pháp: giảm tốc khi gặp mẫu bất thường, quan sát diễn biến theo thời gian/quãng đường, tiến kiểm tra có giới hạn, chọn nhánh theo lộ trình, quay và xác nhận bắt lại line. Không quyết định chỉ từ một mẫu cảm biến.

### 4.4. Đảo màu 350–500 mm

Phải bám được cả cung tròn trong vùng đảo màu. Không thể chỉ lao thẳng qua.

Nếu tín hiệu line đen đã chuẩn hóa `s ∈ [0,1]`, ứng viên line trắng có thể tính `1 − s`. Tuy nhiên, việc chuyển chế độ phải dựa trên mẫu không gian, tính liên tục và nhiều lần đo để tránh nhầm giao lộ. Không chỉ đảo dấu PID. Khi chuyển cần quản lý đạo hàm/tích phân để tránh lệnh lái đột biến.

Thường không cần thêm loại cảm biến nếu mảng hiện tại đo đủ tương phản ở cả hai vùng.

### 4.5. Đứt line 50–70 mm

Với đoạn thẳng 70 mm và tốc độ không đổi, thời gian thiếu line là 140 ms ở 0,5 m/s; 70 ms ở 1 m/s; 35 ms ở 2 m/s.

Giải pháp: giữ hướng chuyển động gần nhất trong giới hạn; encoder đo quãng đường, IMU có thể hỗ trợ hướng; bắt lại line rồi chuyển điều khiển mượt. Quá giới hạn thì tìm lại hoặc dừng. Không quay tìm ngay khi tất cả mắt trắng. Encoder không loại bỏ sai số do trượt bánh.

### 4.6. Tránh vật cản

Cần cảm biến quan sát phía trước; mảng IR nhìn xuống và encoder không đủ để phát hiện vật cản phía trước một cách tin cậy.

- Thử với đúng vật cỡ 20 mm, cao 50 mm và màu đã nêu.
- Kiểm tra vùng nhìn, độ cao lắp và khoảng cách phát hiện.
- Quan sát hai bên hoặc quét có kiểm soát để chọn phía vòng.
- Kết hợp hướng, encoder và IR để trở lại đúng line trong giới hạn luật.
- Vị trí vật thay đổi nên không chỉ dùng lệnh theo quãng đường ghi nhớ.

Ước lượng khoảng cần thiết: `d ≥ v × t_trễ + v²/(2a_phanh) + d_dự_phòng`; khả năng phanh phải đo trên xe thật.

### 4.7. Gờ cao 6 mm

Nguy cơ: mắc gầm, thanh cảm biến đập gờ, nảy xe, mất bám; độ cao/góc cảm biến đổi làm tín hiệu biến thiên.

Giải pháp: kiểm tra hình học gầm và bánh, thiết kế giá cảm biến chỉnh được, giảm tốc cả cụm gờ, quản lý mất tín hiệu ngắn có giới hạn. Không chỉ nâng cảm biến lên trên 6 mm vì có thể làm mất khả năng đọc line.

### 4.8. Dừng đích

Nếu xe dài 250 mm và thẳng với ô 300 mm, dư chiều dọc chỉ 50 mm. Đây là khoảng dư hình học, không phải sai số dừng cho phép ±50 mm.

Cần nhận dạng đích, giảm tốc sớm, tính vị trí cảm biến so với đầu/đuôi xe, dùng encoder hỗ trợ quãng tiến và kiểm tra dừng. Dấu hiệu nhận dạng đích phải xem trên sa bàn chính thức.

## 5. Khảo sát dự án và vai trò đề xuất

| Dự án | Nội dung đáng dùng | Hạn chế/việc cần làm |
|---|---|---|
| Lavender 1.0 / alientanya | MCU, driver, hạ áp dạng module; mảng IR có thể tùy chỉnh; KiCad và Gerber | Không thấy firmware C trong commit đã kiểm tra; cần thêm giao diện encoder/khoảng cách; so pinout module |
| LineFollower-Kwark | STM32F722, 12 IR, encoder; sơ đồ, Gerber, firmware, Qt; ADC DMA và PID riêng hai bánh | Mainboard riêng; chuyển MCU/PCB phải cấu hình lại; chưa đủ cơ sở xác nhận toàn bộ thử thách HRC |
| leonas-kratos | Nucleo-F401RE, 5 TCRT5000, TB6612FNG, encoder, HC-05; schematic/Gerber/project | Encoder chủ yếu bù lệch khi gần đi thẳng trong code đã đọc, không phải hai vòng tốc độ độc lập |
| l1h2/line_follower_stm | LL, encoder, IMU, máy trạng thái, mapping, Pure Pursuit, turbine | Phức tạp; kết cấu váy hút cần đánh giá với gờ; chưa kiểm chứng đầy đủ phần cứng/code |
| Samet STM32 PID | STM32F103C8, QTR-8RC, L298N, Keil, MIT, bài nghiên cứu | Nguồn học thuật toán/báo cáo; không ưu tiên copy toàn bộ phần cứng |
| Pololu | Tài liệu chính hãng, QTRSensors, code 3pi+/Zumo | Code phụ thuộc robot của hãng; thư viện cảm biến không phải bộ dự án xe đầy đủ |
| Arnab Kumar Das | Hướng dẫn lắp Nano/ESP32, giải thích cảm biến/PID, video | Link tải project dẫn tới sản phẩm trả phí; không xem là bộ mã nguồn mở miễn phí hoàn toàn |
| Tamandutech Semreh V2 | ESP32, MCP3008, QRE1113, code PlatformIO và phần cứng nâng cao | Không ưu tiên theo hướng STM32; cấu hình phức tạp cho bản đầu |
| yuvalMARMOR STM32 autonomous | STM32F100, 8 IR và khoảng cách, máy trạng thái, phản ứng vật cản/đỗ xe | Dùng để học tổ chức hành vi; thao tác đỗ xe không đồng nghĩa thuật toán vượt vật cản HRC |

Đánh giá trên là mức phù hợp thiết kế, không phải xếp hạng tốc độ hay chứng nhận chất lượng. Chưa build/flash hoặc chạy thử các repo trên xe của Phúc.

## 6. Những gì đã kiểm tra kỹ trong Lavender

Phiên bản GitHub đã tải và đọc: `3545f811fdbcbdb9896d04e3a3f32ee1afbafd6c`.

- Bản 1.0 dùng STM32F411 Blackpill; tác giả mô tả đã chế tạo và chạy thực tế. Đây là tuyên bố của tác giả, chưa được kiểm chứng độc lập.
- Bản 2.0 được mô tả là WIP với chip STM32 gắn trực tiếp; không phù hợp mục tiêu giữ module MCU.
- Có footprint module TB6612FNG, MP1584, HC-05; nhiều linh kiện phụ và các mảng cảm biến vẫn cần hàn.
- Có mảng QRE1113, TCRT5000 và LED/phototransistor rời; phương án 16 mắt dùng MUX 74HC4067.
- PCB chứa điện trở/tụ SMD và đầu nối FFC 0,5 mm ở một số vị trí. Modular không đồng nghĩa hoàn toàn cắm module mua sẵn.
- Tài liệu chân nối có thông tin ví dụ, không thể dùng thay net thực trong schematic. Phải kiểm tra pinout MCU, module và sơ đồ cùng lúc.
- Không thấy firmware C trong phiên bản đã kiểm tra.
- Chưa xác minh bố trí đầy đủ cho hai encoder và cảm biến vật cản của Phúc.
- Cần kiểm tra nguồn từng module, đường hồi dòng, tụ lọc, footprint và đầu nối trước khi đặt PCB.

## 7. Những gì đã kiểm tra kỹ trong Kwark

- Dùng STM32F722, 12 KTIR0711S, encoder AS5040, module TB6612FNG, motor Pololu và LiPo 7,4 V theo README.
- Có schematic/Gerber cho mainboard, sensor và encoder; code ứng dụng, bootloader và ứng dụng Qt.
- Đã đọc phần code ADC DMA, cập nhật encoder, PID line và PID tốc độ trái/phải.
- Phần điều khiển tạo tốc độ đặt từng bánh từ hiệu chỉnh line rồi dùng phản hồi encoder.
- README mô tả cập nhật dữ liệu mỗi 5 ms; CPU mạnh không đồng nghĩa vòng điều khiển mặc định đã nhanh nhất.
- Code cảm biến đã đọc dùng ngưỡng để xác định mắt active rồi tính trung bình trọng số. Có thể phát triển theo hướng chuẩn hóa analog liên tục.
- Chưa xác nhận cơ chế chuyển màu tự động và toàn bộ logic HRC. Cần bổ sung hoặc kiểm thử riêng.

## 8. Kiến trúc phần cứng đề xuất

| Khối | Phương án hiện tại |
|---|---|
| PCB chính | Bo kết nối và phân phối nguồn theo module thực tế |
| Vi điều khiển | Module STM32 cắm socket; chưa chốt model |
| Driver | Tận dụng module hiện có, xác minh dòng/áp/pinout |
| Cảm biến line | PCB riêng tháo rời, chỉnh được vị trí cơ khí |
| Encoder | Cổng trái/phải, cần xác minh motor có encoder |
| Khoảng cách | Cổng theo model cảm biến đang có; chừa mở rộng khi cần |
| Nguồn | Module hạ áp; nguồn motor và logic bố trí hợp lý, chung GND |
| Giao tiếp | SWD, UART debug; Bluetooth tùy nhu cầu |
| Điều khiển người dùng | Nút bắt đầu, hiệu chuẩn, dừng |

### Lựa chọn MCU

- STM32F411: Cortex-M4 có FPU, tối đa 100 MHz; phù hợp hướng module Blackpill nhưng phải kiểm tra đủ chân ADC/timer.
- STM32F722: Cortex-M7 có FPU, tối đa 216 MHz; bám sát Kwark nhưng module và pinout phải chọn cụ thể.
- STM32G4 từng được khảo sát như họ MCU có ngoại vi analog/motor tốt, chưa chọn làm phương án chính.
- “STM32 C8T6” chưa là tên đầy đủ. Nếu là F103C8T6 Blue Pill, không cắm trực tiếp thay F411 Blackpill.
- “Nucleo” là họ bo, chưa biết mã cụ thể thì chưa quyết định có cần mua thêm MCU.
- Chọn theo số chân ADC, timer encoder/PWM, giao tiếp, kích thước và khả năng debug; không chỉ so MHz.

### Hai module driver

Nếu cả hai là TB6612FNG, một module có thể điều khiển hai motor. Các lựa chọn:

1. Một module cho hai motor: gọn, ít dây.
2. Mỗi module dùng một kênh cho một motor: phân bố nhiệt, không tự tăng giới hạn dòng mỗi kênh.
3. Motor vượt khả năng driver: đổi driver phù hợp sau khi đo/đọc dòng kẹt trục.

Không tự nối song song đầu ra. Thông số TB6612FNG 1,2 A average/3,2 A peak không có nghĩa module chạy liên tục 3,2 A; phải xét điều kiện datasheet và tản nhiệt.

## 9. Chọn PCB IR để tùy chỉnh

| Phương án | Ưu điểm | Đánh đổi | Ưu tiên |
|---|---|---|---|
| QRE1113 8+1/chín mắt | Gọn, analog, thêm quan sát phía trước | Hàn SMD, cần đủ ADC; phải thử hình học | Đề xuất bản đầu |
| TCRT5000 chín mắt | Dễ thao tác hàn linh kiện lớn hơn | Chiếm diện tích; vẫn phải đo độ cao/độ tương phản | Phương án thay thế |
| QRE1113 16 mắt + MUX | Nhiều điểm đo, ít chân ADC | Quét tuần tự, thời gian settling và phần mềm phức tạp | Nâng cấp khi có bằng chứng cần |
| LED IR + phototransistor rời | Chủ động quang học/mạch | Nhiều việc chọn linh kiện và kiểm chứng | Chưa ưu tiên |

Yêu cầu sửa thiết kế:

- Đối chiếu đầu ra cảm biến với dải ADC và điện áp logic MCU.
- Tính lại dòng LED và điện trở tải theo nguồn, linh kiện và khoảng cách thực tế; không sao chép giá trị một cách máy móc.
- Hiệu chuẩn từng kênh; giữ dữ liệu analog.
- Chọn khoảng cách mắt phù hợp line 16–20 mm.
- Mắt +1 nằm trước mảng nên xử lý như thông tin bổ sung, không coi là mắt cùng hàng trong trọng tâm ngang.
- Lỗ/rãnh lắp cho phép đổi độ cao và khoảng cách tới trục bánh.
- Đầu nối chắc chắn, dễ hàn; có thể thay FFC nếu không cần độ gọn đó.
- Chừa tùy chọn điều khiển LED phát IR nếu muốn thử đo bật/tắt để đánh giá ánh sáng môi trường.
- Kiểm tra cả đảo màu, nút giao, đoạn đứt và gờ; không chỉ đường thẳng.

## 10. Kiến trúc phần mềm đề xuất

Luồng điều khiển:

1. ADC thu dữ liệu IR; cân nhắc DMA và timer theo MCU thực tế.
2. Chuẩn hóa, lọc phù hợp, đánh giá mức tin cậy và màu line.
3. Ước lượng vị trí, sai lệch, tình huống sân.
4. Máy trạng thái chọn bám line, qua giao lộ, vượt đoạn đứt, tránh vật, quay lại hoặc dừng.
5. Điều khiển hướng P/PD/PID và chọn tốc độ nền.
6. Tạo tốc độ đặt trái/phải.
7. Encoder đo tốc độ; PI/PID mỗi bánh tạo PWM giới hạn.
8. Log phục vụ thử nghiệm, không chặn vòng điều khiển.

Công thức tham khảo:

- Vị trí: `p = Σ(w_i × s_i) / Σs_i`; không tính khi mẫu số quá nhỏ.
- Sai lệch: `e = p − p_center`.
- PD: `u = Kp × e + Kd × (e − e_prev)/Ts`.
- Tốc độ hai bánh: `vL* = v0 ± u`, `vR* = v0 ∓ u`; dấu phải kiểm tra theo chiều motor và quy ước cảm biến.
- Tần số PWM khác tần số cập nhật điều khiển.

Các trạng thái dự kiến (thiết kế đề xuất, chưa triển khai): CALIBRATE, WAIT_START, TRACK, CROSSING, GAP, AVOID_OBSTACLE, UTURN, FINISH, LOST_LINE, STOP. Chế độ màu có thể quản lý riêng.

Không đặt cứng tần số điều khiển chỉ vì CPU mạnh. Đo thời gian lấy mẫu, độ trễ, jitter và đáp ứng động cơ. Giới hạn tích phân/PWM, xử lý lại lịch sử điều khiển khi chuyển trạng thái.

## 11. Linh kiện đã có và thông tin còn thiếu

| Nội dung Phúc đã nêu | Thông tin cần bổ sung |
|---|---|
| STM32 “C8T6” | Tên đầy đủ, bo hay chip, ảnh/pinout |
| STM32 Nucleo | Mã bo và MCU |
| TB6612FNG; sau đó nói có hai module điều khiển motor | Xác nhận cả hai cùng model không, ảnh hai mặt/thứ tự chân |
| Hai động cơ | Điện áp, tốc độ/tỉ số truyền, dòng tải và kẹt trục, encoder có/không |
| Cảm biến khoảng cách “loại khá xịn” | Model, nguồn, giao tiếp, vùng nhìn và khả năng thấy vật 20 mm |
| Sẵn sàng mua thêm và hàn | Ngân sách, công cụ hàn, khả năng gia công PCB chưa chốt |

Chưa xác nhận pin, bánh, khung, mảng dò line, kích thước xe và encoder cụ thể. Không coi các đề xuất mua thêm là linh kiện đã sở hữu.

## 12. Lộ trình triển khai và kiểm thử

1. Chốt model linh kiện, sơ đồ khối, nguồn và phân bổ chân.
2. Thử một kênh IR trên nền/line thực tế ở nhiều độ cao; chọn linh kiện và điện trở.
3. Thử từng motor/driver; xác định chiều, dòng và phản hồi encoder.
4. Dựng khung thử, gắn mảng IR, chạy chậm với P rồi PD.
5. Hoàn thiện vòng tốc độ hai bánh nếu có encoder.
6. Thử giao lộ/đảo màu/đứt line; tránh vật, vượt gờ và dừng đích.
7. Khi điện, pinout và vị trí cơ khí đã ổn mới chốt PCB toàn bộ.
8. Tăng tốc từng bước, đo tỷ lệ hoàn thành và thời gian nhiều lượt.

Log tối thiểu: timestamp, Ts, raw từng IR, giá trị chuẩn hóa, vị trí/sai lệch, độ tin cậy, trạng thái, tốc độ đặt/đo từng bánh, PWM, lỗi mất line và thời gian hoàn thành.

Tiêu chí trước khi đặt PCB: không xung đột chân; đúng footprint module; điện áp đúng; đủ cổng encoder/khoảng cách; dòng và đường nguồn phù hợp; mảng IR phân biệt được các bề mặt; giá cảm biến vượt gờ; đầu nối giữ chắc. Đây là checklist thiết kế đề xuất.

## 13. Các điểm cần xác nhận với BTC

- Cách đo góc nhọn 60–80°.
- Xác nhận đoạn đứt line 50–70 mm do lỗi chữ trên slide.
- Cách đo khoảng cách giữa các gờ và thông số gờ sau thử nghiệm.
- Dấu hiệu nhận biết vùng đích.
- Sa bàn, lộ trình bắt buộc và cách áp dụng giới hạn mất line khi tránh vật cản.
- Các cập nhật thể lệ/lịch sau bản workshop đã cung cấp.

## 14. Danh sách nguồn và liên kết

### Nguồn ưu tiên

- [Lavender — đúng commit đã kiểm tra](https://github.com/alientanya/line-follower-PCB/tree/3545f811fdbcbdb9896d04e3a3f32ee1afbafd6c)
- [Lavender README](https://github.com/alientanya/line-follower-PCB/blob/3545f811fdbcbdb9896d04e3a3f32ee1afbafd6c/README.md)
- [Kwark](https://github.com/konrad1s/LineFollower-Kwark)
- [leonas-kratos](https://github.com/leonas-kratos/LineFollower-Robot)
- [l1h2 STM32](https://github.com/l1h2/line_follower_stm)
- [Samet STM32 PID](https://github.com/sametoguten/STM32-Line-Follower-with-PID)
- [Bài nghiên cứu PID Controller Optimization for Low-cost Line Follower Robots](https://arxiv.org/abs/2111.04149)
- [STM32 autonomous / yuvalMARMOR](https://github.com/yuvalMARMOR/stm32-autonomous-line-follower)

### Nguồn bổ trợ đã trao đổi

- [Pololu hướng dẫn PID](https://www.pololu.com/docs/0J21/7.c)
- [Pololu QTRSensors](https://github.com/pololu/qtr-sensors-arduino)
- [Pololu 3pi+ LineFollowerPID](https://github.com/pololu/pololu-3pi-plus-32u4-arduino-library/blob/master/examples/LineFollowerPID/LineFollowerPID.ino)
- [Pololu Zumo LineFollower](https://github.com/pololu/zumo-32u4-arduino-library/blob/master/examples/LineFollower/LineFollower.ino)
- [Arnab Arduino Nano](https://www.arnabkumardas.com/line-follower-robot/arduino-nano-qtr-8rc-line-follower-robot-v1/)
- [Arnab ESP32](https://www.arnabkumardas.com/platforms/everything-esp/esp32-qtr-8rc-pid-line-follower-robot-v1/)
- [Semreh V2](https://github.com/Tamandutech/LineFollower_SemrehV2_Code)
- [Technoxian STM32F411 / LSA08](https://github.com/SouriRishik/LineFollower_Technoxian) — đã khảo sát mô tả, không chọn làm nền chính.
- [STM32F411 — ST](https://www.st.com/en/microcontrollers-microprocessors/stm32f411.html)
- [TB6612FNG — datasheet Toshiba](https://toshiba.semicon-storage.com/info/datasheet_en_20141001.pdf?did=10660)

### Hai thiết kế HeyPCB chưa đọc được

- https://heypcb.ai/p/30ed8b04d528?view=pcb
- https://heypcb.ai/p/3c236f9629aa?view=pcb

Truy cập trả HTTP 403 trong phiên khảo sát. Chưa xác định nội dung hoặc kết luận chúng tương ứng dự án nào. Cần bản xuất `.kicad_sch` và `.kicad_pcb`, hoặc schematic PDF để phân tích. Gerber/ảnh PCB không thay thế đầy đủ schematic cho kiểm tra điện.

## 15. Trạng thái kết luận

**Đã rõ:** mục tiêu STM32, dùng module MCU, tận dụng driver, sẵn sàng hàn PCB IR riêng; cần xử lý đủ các nhóm thử thách HRC.

**Đang ưu tiên:** phần cứng theo Lavender 1.0; kiến trúc điều khiển theo Kwark; mảng QRE1113 8+1/chín mắt là phương án khởi đầu để thử nghiệm.

**Chưa chốt:** mã MCU/module, cấu hình driver, motor/encoder, pin, model IR cuối cùng, số mắt/khoảng cách/chiều cao, nguồn, sơ đồ chân và BOM.

**Chưa thực hiện:** thiết kế PCB mới, build/flash firmware, đo trên robot, xác nhận đạt thể lệ hoặc đạt tốc độ cụ thể.

**Bước tiếp theo:** nhận thông số/ảnh linh kiện thực có và file hai bo HeyPCB, sau đó lập bảng nguồn–chân và chọn cấu hình để bắt đầu kiểm thử từng khối.
