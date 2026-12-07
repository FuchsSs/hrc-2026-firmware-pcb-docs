# HRC 2026 — Bộ Gói Firmware, Công Cụ Nạp, Sơ Đồ Mạch & Tài Liệu Tổng Hợp (Bản Mới Nhất)

Gói này tổng hợp toàn bộ mã nguồn thuật toán đang nạp thực tế trên STM32F103C8T6 (`HRC_2026_Official_Working_v5_4EyeLog`), file nạp sẵn, công cụ nạp/debug SWD, sơ đồ đấu nối & PCB KiCad, và hồ sơ tài liệu mới nhất.

## Cấu trúc thư mục

1. **`01_firmware_v5/`** — Mã nguồn PlatformIO C++ đầy đủ (`platformio.ini`, `include/`, `src/`) của bản firmware mới nhất (`v5_4EyeLog`).
2. **`02_binaries_ready_to_flash/`** — File biên dịch sẵn `firmware.bin` và `firmware.elf` (đúng bản đang nạp thực tế trong `.last_flashed_elf`).
3. **`03_tools_flash_debug/`** — Công cụ nạp & debug qua ST-Link:
   - `flash_v5.sh` / `flash.sh`: Nạp nhanh qua OpenOCD / ST-Link.
   - `debug.sh`: Chế độ debug nhanh.
   - `swd_terminal.py`: Đọc log & chỉnh tham số trực tiếp qua SWD (không cần USB-UART).
   - `read_flight_log.py`: Đọc & xuất dữ liệu hộp đen (`flight_log`) từ Flash/RAM.
4. **`04_so_do_mach_va_PCB/`** — Sơ đồ mạch & PCB:
   - `so_do_dau_noi_bluepill.png`: Sơ đồ đấu nối tổng thể STM32 BluePill.
   - `schematic_perfect.pdf`, `perfect_page-1.png`, `perfect_page-2.png`: Sơ đồ nguyên lý (Schematic).
   - `pcb_routed_final.pdf`: Bản vẽ mạch in đã đi dây hoàn chỉnh.
   - `kicad_source/`: File gốc KiCad (`My_PCB.kicad_pro`, `.kicad_sch`, `.kicad_pcb`, `TCRT_sensors.kicad_sch`).
5. **`05_tai_lieu_tong_hop/`** — Hồ sơ sản phẩm & tài liệu thuyết trình / phỏng vấn:
   - `HỒ SƠ SẢN PHẨM VÒNG SHOW OFF - HUST ROBOTICS COMPETITION 2026.md`
   - `HO_SO_SHOWOFF_PHAN_3.md`
   - `01_TOM_TAT_TRINH_BAY_VA_PHONG_VAN.md`, `04_DAN_Y_SLIDE_10_TRANG.md`, `05_ON_TAP_PHONG_VAN_DAY_DU.md`
   - `03_ban_do_sa_ban_2000x2000.png`
   - `tong-hop-du-an-line-follower-HRC-2026.md`
   - `flight_log_dump.csv`, `motor_tune_log.csv`

---

## Cách nạp nhanh lên STM32F103C8T6 (BluePill)

### Cách 1: Nạp trực tiếp file `.bin` / `.elf` sẵn (không cần cài PlatformIO)
Cắm ST-Link V2 vào chân SWDIO / SWCLK / GND / 3V3 rồi chạy:
```bash
# Dùng STM32CubeProgrammer hoặc st-flash:
st-flash write 02_binaries_ready_to_flash/firmware.bin 0x08000000

# Hoặc dùng OpenOCD:
openocd -f interface/stlink.cfg -f target/stm32f1x.cfg \
  -c "program 02_binaries_ready_to_flash/firmware.elf verify reset exit"
```

### Cách 2: Biên dịch & nạp bằng PlatformIO
```bash
cd 01_firmware_v5
pio run -e line_run_64k -t upload
```

---

## Phần mềm mô phỏng 3D MuJoCo (kèm Web 2D Editor & CAD/Sensor Lab)
Mã nguồn phần mềm mô phỏng 3D chạy trực tiếp firmware `v5` này đã được đẩy sẵn lên GitHub:
- **GitHub:** https://github.com/FuchsSs/hrc-lfr-sim-3d
