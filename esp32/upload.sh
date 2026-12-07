#!/bin/bash
# ESP32 (CYD) Build & Upload
# Verwendung: ./upload.sh [cyd|cyd2usb] [PORT]
#   ./upload.sh                      # Standard-CYD (ILI9341), Port automatisch
#   ./upload.sh cyd2usb              # CYD2USB (ST7789)
#   ./upload.sh cyd /dev/ttyUSB1     # Port fest vorgeben

set -e
cd "$(dirname "$0")"
source ../shared/find_pio.sh

ENV="${1:-cyd}"
PORT="$2"

echo "🔨 Build & Upload '${ENV}'..."
"$PIO" run -e "$ENV" -t upload ${PORT:+--upload-port "$PORT"}
