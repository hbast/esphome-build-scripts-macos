#!/bin/bash

# ESPHome Clean Script
# Löscht Build-Cache für sauberen Neustart

set -e

# Farben für Output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

CONFIG_FILE="${1:-basic_setup.yaml}"

echo -e "${GREEN}=== ESPHome Clean ===${NC}"
echo -e "Config: ${YELLOW}${CONFIG_FILE}${NC}"
echo ""

# Clean mit Docker
docker run --rm \
    -v "${PWD}":/config \
    -v esphome-cache:/config/.esphome \
    ghcr.io/esphome/esphome:2025.10.3 \
    clean "${CONFIG_FILE}"

echo ""
echo -e "${GREEN}✓ Cache gelöscht!${NC}"
echo -e "${YELLOW}Tipp: Verwende './build.sh' für einen sauberen Build${NC}"
