#!/bin/bash

# ESPHome Native Logs Script
# Zeigt serielle Logs vom ESP32 mit pyserial-miniterm

set -e

# Farben für Output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

PORT="${1:-/dev/cu.usbmodem1101}"
BAUD="${2:-115200}"

echo -e "${GREEN}=== ESPHome Logs ===${NC}"
echo -e "Port: ${YELLOW}${PORT}${NC}"
echo -e "Baud: ${YELLOW}${BAUD}${NC}"
echo -e "${YELLOW}Drücke Ctrl+] zum Beenden${NC}"
echo ""

# Prüfe ob Port existiert
if [ ! -e "${PORT}" ]; then
    echo -e "${RED}Fehler: Port ${PORT} nicht gefunden!${NC}"
    exit 1
fi

# Aktiviere venv falls vorhanden
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "${SCRIPT_DIR}/venv/bin/activate" ]; then
    source "${SCRIPT_DIR}/venv/bin/activate"
fi

# Prüfe ob pyserial installiert ist
if ! python3 -c "import serial.tools.miniterm" 2>/dev/null; then
    echo -e "${YELLOW}pyserial wird installiert...${NC}"
    pip install pyserial
fi

# Starte miniterm
python3 -m serial.tools.miniterm "${PORT}" "${BAUD}" --raw
