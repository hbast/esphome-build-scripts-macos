#!/bin/bash

# ESPHome Build Script
# Kompiliert die angegebene YAML-Datei mit Docker

set -e

# Farben für Output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Standard-Config oder erste Argument
CONFIG_FILE="${1:-basic_setup.yaml}"

echo -e "${GREEN}=== ESPHome Build ===${NC}"
echo -e "Config: ${YELLOW}${CONFIG_FILE}${NC}"
echo ""

# Prüfe ob Config existiert
if [ ! -f "${CONFIG_FILE}" ]; then
    echo -e "${RED}Fehler: ${CONFIG_FILE} nicht gefunden!${NC}"
    exit 1
fi

# Build mit Docker
docker run --rm \
    -v "${PWD}":/config \
    -v esphome-cache:/config/.esphome \
    ghcr.io/esphome/esphome:2025.10.3 \
    compile "${CONFIG_FILE}"

echo ""
echo -e "${GREEN}✓ Build erfolgreich!${NC}"
echo -e "Binary: ${YELLOW}.esphome/build/*/firmware.bin${NC}"
