#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

OOCD="${OPENOCD_BIN:-$HOME/.platformio/packages/tool-openocd/bin/openocd}"
OSCR="${OPENOCD_SCRIPTS:-$HOME/.platformio/packages/tool-openocd/openocd/scripts}"
if [ ! -x "$OOCD" ]; then
    OOCD="$(command -v openocd || true)"
    OSCR="${OPENOCD_SCRIPTS:-/usr/share/openocd/scripts}"
fi
if [ -z "$OOCD" ] || [ ! -x "$OOCD" ]; then
    echo "[LOI] Khong tim thay openocd! Hay cai PlatformIO hoac openocd truoc."
    exit 1
fi

BUILT_ELF="$PKG_ROOT/firmware_bluepill_f103c8/.pio/build/line_run_64k/firmware.elf"
PREBUILT_ELF="$PKG_ROOT/binaries_ready_to_flash/firmware.elf"
TARGET="${1:-}"
if [ -z "$TARGET" ]; then
    if [ -f "$BUILT_ELF" ]; then
        TARGET="$BUILT_ELF"
    else
        TARGET="$PREBUILT_ELF"
    fi
fi

if [ ! -f "$TARGET" ]; then
    echo "[LOI] Khong tim thay file ELF: $TARGET"
    exit 1
fi

echo ">>> Dang nap firmware v5 qua ST-LINK/V2..."
echo "    ELF: $TARGET"
for spd in 100 50; do
    echo ">>> Ket noi SWD @ ${spd} kHz..."
    timeout 25 "$OOCD" -s "$OSCR" -f interface/stlink.cfg -f target/stm32f1x.cfg \
        -c "adapter speed $spd; program $TARGET verify reset exit" >/tmp/hrc_v5_flash.log 2>&1 || true
    if grep -q "Verified OK" /tmp/hrc_v5_flash.log; then
        echo "============================================================"
        echo "  [THANH CONG] Da nap & Verified OK ban v5 (@ ${spd} kHz)"
        echo "============================================================"
        exit 0
    fi
    sleep 0.4
done

echo "[THAT BAI] Khong nap duoc. 10 dong loi cuoi:"
tail -n 10 /tmp/hrc_v5_flash.log
exit 1
