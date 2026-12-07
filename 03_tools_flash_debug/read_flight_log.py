#!/usr/bin/env python3
"""Read onboard FlightLogBuffer from STM32 RAM (if still powered) or Flash 0x0800F000 (if power-cycled)."""

import csv
import os
import struct
import subprocess
import sys

DEFAULT_ELF = "/home/fuchs/Documents/HRC_LINE_FOLLOWER/HRC_2026_Official_Working_v5_4EyeLog/binaries_ready_to_flash/firmware.elf"
LAST_FILE = "/home/fuchs/Documents/HRC_LINE_FOLLOWER/.last_flashed_elf"
ELF = os.environ.get("SWD_ELF", "")
if not ELF and os.path.exists(LAST_FILE):
    cand = open(LAST_FILE, encoding="utf-8").read().strip()
    if os.path.exists(cand):
        ELF = cand
if not ELF or not os.path.exists(ELF):
    ELF = DEFAULT_ELF
NM = "/home/fuchs/.platformio/packages/toolchain-gccarmnoneeabi/bin/arm-none-eabi-nm"
OOCD = "/home/fuchs/.platformio/packages/tool-openocd/bin/openocd"
OSCR = "/home/fuchs/.platformio/packages/tool-openocd/openocd/scripts"
OUT_CSV = "/home/fuchs/Documents/HRC_LINE_FOLLOWER/flight_log_dump.csv"

FLASH_ADDR = 0x0800F000
MAGIC = 0x48524334  # "HRC4"
CAP = 500
ENTRY_FMT = "<HhBBBbbbH"
ENTRY_SIZE = struct.calcsize(ENTRY_FMT)  # 12 bytes

STATES = [
    "IDLE", "FOLLOW", "GAP_HOLD", "SEARCH_L", "SEARCH_R",
    "INV_FOLLOW", "CROSS_CHK", "FIN_ENTER", "JUNC_TURN",
    "OBS_AVOID", "OBS_STOP", "STOP_LOST", "STOP_FIN",
]


def find_addr(sym):
    out = subprocess.check_output([NM, ELF], text=True)
    for line in out.splitlines():
        parts = line.split()
        if len(parts) >= 3 and parts[2] == sym:
            return int(parts[0], 16)
    raise RuntimeError(f"Symbol not found: {sym}")


def dump_mem(addr, size, tmp_path):
    for spd in (100, 50):
        cmd = f"adapter speed {spd}; init; halt; dump_image {tmp_path} 0x{addr:08x} {size}; resume; exit"
        p = subprocess.run(
            [OOCD, "-s", OSCR, "-f", "interface/stlink.cfg", "-f", "target/stm32f1x.cfg", "-c", cmd],
            capture_output=True, text=True,
        )
        if p.returncode == 0 and os.path.exists(tmp_path) and os.path.getsize(tmp_path) == size:
            return open(tmp_path, "rb").read()
    return None


def decode_buffer(buf, cap):
    magic, count, head, total = struct.unpack_from("<IHHI", buf, 0)
    if magic != MAGIC or count == 0 or count > cap:
        return None
    entries = []
    if count < cap:
        indices = range(count)
    else:
        indices = [(head + i) % cap for i in range(count)]
    for idx in indices:
        off = 12 + idx * ENTRY_SIZE
        if off + ENTRY_SIZE > len(buf):
            break
        t10, dist, st, nbits, rbits, err10, pl, pr, _ = struct.unpack_from(ENTRY_FMT, buf, off)
        entries.append((t10 / 100.0, dist, st, nbits, rbits, err10 / 10.0, pl, pr))
    return total, entries


def bits_str(b):
    return "".join("1" if (b & (1 << i)) else "0" for i in range(5))


def main():
    ram_addr = find_addr("g_flight_log")
    print(">>> Dang doc log tu RAM STM32 (neu xe van dang bat nguon)...")
    ram_raw = dump_mem(ram_addr, 12 + CAP * ENTRY_SIZE, "/tmp/hrc_flog_ram.bin")
    decoded = decode_buffer(ram_raw, CAP) if ram_raw else None
    source = "RAM (live)"

    if not decoded:
        print(">>> RAM trong (xe da tat nguon hoac reset), chuyen sang doc tu Flash 0x0800F000...")
        fl_raw = dump_mem(FLASH_ADDR, 4096, "/tmp/hrc_flog_flash.bin")
        decoded = decode_buffer(fl_raw, 330) if fl_raw else None
        source = "FLASH (saved on STOP_FIN)"

    if not decoded:
        print("[CHUA CO LOG] Khong tim thay du lieu HRC4 trong RAM lan Flash.")
        print("Hay bat nguon cho xe chay 1 luot (giu nguyen nguon hoac de xe tu STOP_FIN) roi cam ST-LINK doc lai!")
        sys.exit(1)

    total, entries = decoded
    print(f"\n=== DA DOC {len(entries)} MAU LOG TU {source} (tong {total} su kien) ===")
    with open(OUT_CSV, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["time_s", "dist_mm", "state", "S1_S5", "RAW", "hint", "armed", "err", "pwm_L", "pwm_R"])
        for t_s, dist, st, nbits, rbits, err, pl, pr in entries:
            st_name = STATES[st] if st < len(STATES) else f"ST{st}"
            s_str = bits_str(nbits & 0x1F)
            r_str = bits_str(rbits & 0x1F)
            h_val = (nbits >> 5) & 0x03
            h_ch = "L" if h_val == 1 else ("R" if h_val == 2 else "-")
            armed = 1 if (nbits & 0x80) else 0
            w.writerow([f"{t_s:.2f}", dist, st_name, s_str, r_str, h_ch, armed, f"{err:.1f}", pl, pr])

    print(f"Da luu full CSV tai: {OUT_CSV}")
    print("\n--- 25 MAU CUOI CUNG ---")
    for t_s, dist, st, nbits, rbits, err, pl, pr in entries[-25:]:
        st_name = STATES[st] if st < len(STATES) else f"ST{st}"
        s_str = bits_str(nbits & 0x1F)
        r_str = bits_str(rbits & 0x1F)
        h_val = (nbits >> 5) & 0x03
        h_ch = "L" if h_val == 1 else ("R" if h_val == 2 else "-")
        armed = "A" if (nbits & 0x80) else "-"
        print(f"[{t_s:5.2f}s] d={dist:4d}mm {st_name:<10} S={s_str} RAW={r_str} H={h_ch} {armed} e={err:+4.1f} L={pl:+3d} R={pr:+3d}")


if __name__ == "__main__":
    main()
