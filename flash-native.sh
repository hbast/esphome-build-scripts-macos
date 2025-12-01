#!/bin/bash

# ESPHome Native Flash Script (ohne Docker)
# Nutzt esptool direkt auf macOS

set -e

# Farben für Output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Standard-Config oder erste Argument
CONFIG_FILE="${1:-basic_setup.yaml}"
PORT="${2:-/dev/cu.usbmodem1101}"

echo -e "${GREEN}=== ESPHome Native Flash ===${NC}"
echo -e "Config: ${YELLOW}${CONFIG_FILE}${NC}"
echo -e "Port:   ${YELLOW}${PORT}${NC}"
echo ""

# Prüfe ob Port existiert
if [ ! -e "${PORT}" ]; then
    echo -e "${RED}Fehler: Port ${PORT} nicht gefunden!${NC}"
    echo -e "${BLUE}Verfügbare Ports:${NC}"
    ls -l /dev/cu.* 2>/dev/null || echo "Keine USB-Geräte gefunden"
    exit 1
fi

# Extrahiere Build-Dateien aus Docker-Volume
echo -e "${BLUE}Extrahiere Build-Dateien aus Docker-Volume...${NC}"
rm -rf /tmp/esphome-flash
mkdir -p /tmp/esphome-flash

docker run --rm \
    -v esphome-cache:/cache \
    -v /tmp/esphome-flash:/output \
    alpine sh -c "cp -r /cache/build/lilygo/.pioenvs /output/ 2>/dev/null || exit 1"

if [ ! -d "/tmp/esphome-flash/.pioenvs" ]; then
    echo -e "${RED}Fehler: Build-Dateien nicht gefunden!${NC}"
    echo -e "${YELLOW}Führe zuerst './build.sh ${CONFIG_FILE}' aus${NC}"
    exit 1
fi

# Finde die Dateien
FIRMWARE=$(find /tmp/esphome-flash/.pioenvs -name "firmware.bin" | head -1)
BOOTLOADER=$(find /tmp/esphome-flash/.pioenvs -name "bootloader.bin" | head -1)
PARTITIONS=$(find /tmp/esphome-flash/.pioenvs -name "partitions.bin" | head -1)

if [ -z "$FIRMWARE" ] || [ -z "$BOOTLOADER" ] || [ -z "$PARTITIONS" ]; then
    echo -e "${RED}Fehler: Nicht alle benötigten Dateien gefunden!${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Build-Dateien gefunden${NC}"

# Aktiviere venv falls vorhanden
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "${SCRIPT_DIR}/venv/bin/activate" ]; then
    source "${SCRIPT_DIR}/venv/bin/activate"
fi

# Prüfe ob esptool installiert ist
if ! command -v esptool.py &> /dev/null; then
    echo -e "${RED}Fehler: esptool nicht gefunden!${NC}"
    echo -e "${YELLOW}Installiere mit: source venv/bin/activate && pip install esptool${NC}"
    exit 1
fi

echo -e "${BLUE}Flashe Firmware...${NC}"

# Flash mit esptool
esptool.py \
    --before default_reset \
    --after hard_reset \
    --baud 460800 \
    --port "${PORT}" \
    --chip esp32s3 \
    write_flash -z \
    --flash_mode dio \
    --flash_freq 80m \
    --flash_size detect \
    0x0000 ${BOOTLOADER} \
    0x8000 ${PARTITIONS} \
    0x10000 ${FIRMWARE}

echo ""
echo -e "${GREEN}✓ Flash erfolgreich!${NC}"
echo -e "${BLUE}Tipp: Verwende './logs.sh' um die Logs zu sehen${NC}"
