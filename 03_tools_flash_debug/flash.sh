#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/fuchs/Documents/HRC_LINE_FOLLOWER"
OOCD="/home/fuchs/.platformio/packages/tool-openocd/bin/openocd"
OSCR="/home/fuchs/.platformio/packages/tool-openocd/openocd/scripts"

ELF_V1="$ROOT/HRC_2026_Official_Working_v1/binaries_ready_to_flash/firmware.elf"
ELF_V2="$ROOT/HRC_2026_Official_Working_v2/binaries_ready_to_flash/firmware.elf"
ELF_V3="$ROOT/HRC_2026_Official_Working_v3/binaries_ready_to_flash/firmware.elf"
ELF_V4="$ROOT/HRC_2026_Official_Working_v4_S3/binaries_ready_to_flash/firmware.elf"
ELF_V5="$ROOT/HRC_2026_Official_Working_v5_4EyeLog/binaries_ready_to_flash/firmware.elf"
ELF_DEV="$ROOT/HRC_2026_BluePill_newBt4pc0de_v2/HRC/firmware_bluepill_f103c8/.pio/build/line_run_64k/firmware.elf"

choice="${1:-}"
if [ -z "$choice" ]; then
    echo "============================================================"
    echo "  HRC 2026 - CHON BAN FIRMWARE DE NAP QUA ST-LINK"
    echo "============================================================"
    echo "  1) v1   : Ban CHINH THUC v1 (da chot, dung tai vach 2)"
    echo "  2) v2   : Ban CHINH THUC v2 (v1 + lui thang 65mm vao giua o Finish)"
    echo "  3) v3   : Ban 4 mat S1..S4 (bo S5 + vien Finish 3mm + lui 65mm + toc 14%)"
    echo "  4) v4   : Ban v1 + chuan S3 (mat S3&S4 tien 220mm dung giua o + hop den)"
    echo "  5) v5   : Ban 5 mat S1..S5 + toc 12% + dung giua o 220mm + hop den 125s"
    echo "  6) dev  : Ban thu nghiem (s_wide_bar_mask + test ngan 350mm)"
    echo "============================================================"
    read -rp "Nhap 1..6 (hoac v1/v2/v3/v4/v5/dev): " choice
fi

case "$choice" in
    1|v1|V1)   TARGET="$ELF_V1";  LABEL="Official_Working_v1" ;;
    2|v2|V2)   TARGET="$ELF_V2";  LABEL="Official_Working_v2 (Finish lui 65mm)" ;;
    3|v3|V3)   TARGET="$ELF_V3";  LABEL="Official_Working_v3 (4-eye S1..S4 + Finish 3mm + lui 65mm)" ;;
    4|v4|V4)   TARGET="$ELF_V4";  LABEL="Official_Working_v4_S3 (v1 + S3&S4 220mm + hop den)" ;;
    5|v5|V5)   TARGET="$ELF_V5";  LABEL="Official_Working_v5 (5 mat S1..S5 + toc 12% + dung 220mm + hop den 125s)" ;;
    6|dev|DEV) TARGET="$ELF_DEV"; LABEL="Dev (s_wide_bar_mask + 350mm)" ;;
    *)
        echo "[LOI] Khong hop le: '$choice'. Dung: ./flash.sh [v1 | v2 | v3 | v4 | v5 | dev]"
        exit 1
        ;;
esac

if [ ! -f "$TARGET" ]; then
    echo "[LOI] Khong tim thay file: $TARGET"
    exit 1
fi

if ! lsusb | grep -qiE "0483:3748|st-link|stlink"; then
    echo "[LOI] Chua thay USB ST-LINK/V2! Hay cam lai ST-LINK roi chay lai."
    exit 1
fi

# Tam dung swd_terminal.py neu dang mo de tranh tranh cong USB ST-LINK
PIDS=$(pgrep -f "python3 $ROOT/swd_terminal.py" || true)
if [ -n "$PIDS" ]; then
    kill -STOP $PIDS 2>/dev/null || true
    sleep 0.4
fi

echo ">>> Dang nap [$LABEL]..."
echo "    File: $TARGET"

OK=0
for spd in 100 50; do
    echo ">>> Thu ket noi SWD @ ${spd} kHz..."
    timeout 25 "$OOCD" -s "$OSCR" -f interface/stlink.cfg -f target/stm32f1x.cfg \
        -c "adapter speed $spd; program $TARGET verify reset exit" >/tmp/hrc_flash.log 2>&1 || true
    if grep -q "Verified OK" /tmp/hrc_flash.log; then
        OK=1
        echo "============================================================"
        echo "  [THANH CONG] Da nap & Verified OK ban: $LABEL (@ ${spd} kHz)"
        echo "============================================================"
        echo "$TARGET" > "$ROOT/.last_flashed_elf"
        break
    fi
    sleep 0.4
done

if [ -n "$PIDS" ]; then
    kill -CONT $PIDS 2>/dev/null || true
fi

if [ "$OK" -ne 1 ]; then
    echo "[THAT BAI] Khong nap duoc. 10 dong loi cuoi:"
    tail -n 10 /tmp/hrc_flash.log
    exit 1
fi
