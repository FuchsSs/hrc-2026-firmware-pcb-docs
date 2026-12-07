#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/fuchs/Documents/HRC_LINE_FOLLOWER"
OOCD="/home/fuchs/.platformio/packages/tool-openocd/bin/openocd"
OSCR="/home/fuchs/.platformio/packages/tool-openocd/openocd/scripts"
DEFAULT_ELF="$ROOT/HRC_2026_Official_Working_v1/binaries_ready_to_flash/firmware.elf"

if [ -f "$ROOT/.last_flashed_elf" ]; then
    ACTIVE_ELF="$(cat "$ROOT/.last_flashed_elf")"
else
    ACTIVE_ELF="$DEFAULT_ELF"
fi
[ -f "$ACTIVE_ELF" ] || ACTIVE_ELF="$DEFAULT_ELF"

run_scan() {
    echo ">>> Quet 150 mau truc tiep thanh ghi GPIOB->IDR (S1..S5 = PB5,8,9,10,11) @ ~20 Hz..."
    echo "    Hay lia dau xe qua lai vach den trong 7 giay!"
    python3 - <<'PY'
import subprocess, re, time
OOCD = "/home/fuchs/.platformio/packages/tool-openocd/bin/openocd"
OSCR = "/home/fuchs/.platformio/packages/tool-openocd/openocd/scripts"
tcl = """
adapter speed 100
init
for {set i 0} {$i < 150} {incr i} {
    set b [mrw 0x40010c08]
    echo [format "S%03d PB=%04x" $i $b]
    after 40
}
exit
"""
t0 = time.time()
p = subprocess.run([OOCD, "-s", OSCR, "-f", "interface/stlink.cfg", "-f", "target/stm32f1x.cfg", "-c", tcl],
                   capture_output=True, text=True)
dt = time.time() - t0
lines = [l.strip() for l in (p.stdout + "\n" + p.stderr).splitlines() if l.strip().startswith("S") and "PB=" in l]
print(f"Thu duoc {len(lines)} mau trong {dt:.2f}s ({len(lines)/max(dt,0.01):.1f} Hz)")
if not lines:
    print("Loi ket noi SWD:", (p.stderr or p.stdout)[-300:])
    raise SystemExit(1)
counts, z, o = {}, [0]*5, [0]*5
for l in lines:
    m = re.search(r"PB=([0-9a-fA-F]+)", l)
    if not m: continue
    pb = int(m.group(1), 16)
    bits = [(pb >> bit) & 1 for bit in (5, 8, 9, 10, 11)]
    for k, v in enumerate(bits):
        if v == 0: z[k] += 1
        else: o[k] += 1
    s = "".join(str(v) for v in bits)
    counts[s] = counts.get(s, 0) + 1
print("Cac mau RAW (0=vach den, 1=nen trang):", counts)
for k, name in enumerate(["S1(PB5)", "S2(PB8)", "S3(PB9)", "S4(PB10)", "S5(PB11)"]):
    status = "OK" if (z[k] > 0 and o[k] > 0) else ("CHI THAY 1" if z[k] == 0 else "CHI THAY 0")
    print(f"  {name:<9}: 0={z[k]:3d} | 1={o[k]:3d}  [{status}]")
PY
}

mode="${1:-}"
if [ -z "$mode" ]; then
    echo "============================================================"
    echo "  HRC 2026 - CONG CU DEBUG TONG HOP QUA ST-LINK"
    echo "  ELF dang khop: $(basename "$(dirname "$(dirname "$ACTIVE_ELF")")")/$(basename "$ACTIVE_ELF")"
    echo "============================================================"
    echo "  1) term : Mo SWD Live Terminal (xem mat, PID, wtest, tl/tr, s/x)"
    echo "  2) scan : Quet nhanh 5 mat cam bien 150 mau @ 20 Hz (PB5,8,9,10,11)"
    echo "  3) log  : Xem 20 dong log gan nhat (motor_tune_log.csv)"
    echo "  4) usb    : Kiem tra ket noi ST-LINK & tien trinh dang chay"
    echo "  5) flight : Doc hop den hanh trinh (RAM/Flash) sau khi chay xong khong day!"
    echo "============================================================"
    read -rp "Chon 1/2/3/4/5: " mode
fi

case "$mode" in
    1|term)
        SWD_ELF="$ACTIVE_ELF" python3 "$ROOT/swd_terminal.py"
        ;;
    2|scan)
        run_scan
        ;;
    3|log)
        if [ -f "$ROOT/motor_tune_log.csv" ]; then
            tail -n 20 "$ROOT/motor_tune_log.csv"
        else
            echo "Chua co file motor_tune_log.csv."
        fi
        ;;
    4|usb)
        echo "--- USB ST-LINK ---"
        lsusb | grep -iE "0483:3748|st-link|stlink" || echo "CHUA CAM ST-LINK"
        echo "--- TIEN TRINH DEBUG ---"
        ps -ef | grep -E "openocd|swd_terminal" | grep -v grep || echo "Khong co tien trinh nao dang chiem cong."
        ;;
    5|flight)
        python3 "$ROOT/read_flight_log.py"
        ;;
    *)
        echo "Dung: ./debug.sh [term | scan | log | usb | flight]"
        exit 1
        ;;
esac
