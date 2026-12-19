#!/bin/bash

# Determine script location and source logger.sh relative to this script
SOURCE_DIR="$(cd "$(dirname ${BASH_SOURCE[0]})" && pwd)"

if [[ -f "${SOURCE_DIR}/helper.sh" ]]; then
    source "${SOURCE_DIR}/helper.sh"
else
    echo "[ERROR] Required module helper.sh not found in ${SOURCE_DIR}" >&2
    exit 1
fi

if [[ $EUID -ne 0 ]]; then
   echo "[ERROR] This script must be run as root or with sudo."
   exit 1
fi

main_info "GOOGLE ANTIGRAVITY AUTOMATED UPDATE"

read -r -p "Enter AGY_TAR_URL: " AGY_TAR_URL
if [[ -z "${AGY_TAR_URL}" ]]; then
    echo "[ERROR] AGY_TAR_URL cannot be empty." >&2
    exit 1
fi
AGY_INSTALL_DIR="/opt"
AGY_OLD_PATH="${AGY_INSTALL_DIR}/Antigravity-x64"
AGY_NEW_PATH="${AGY_INSTALL_DIR}/antigravity"
AGY_BIN_PATH="${AGY_NEW_PATH}/antigravity"
AGY_ICON_PATH="${AGY_NEW_PATH}/antigravity.png"

pause_step "Downloading newest tar archive and extracting into ${AGY_INSTALL_DIR}"

TMP_DIR=$(mktemp -d)
echo "Downloading release archive from ${AGY_TAR_URL}"

wget -q "${AGY_TAR_URL}" -O "${TMP_DIR}/antigravity-latest.tar.gz" 2>/dev/null
tar -xzf "${TMP_DIR}/antigravity-latest.tar.gz" -C "${AGY_INSTALL_DIR}"
rm -rf "${TMP_DIR}"

pause_step "Copy icon to ${AGY_OLD_PATH}"
cp "${AGY_ICON_PATH}" "${AGY_OLD_PATH}/antigravity.png"

pause_step "Remove old ${AGY_NEW_PATH}"
rm -rf "${AGY_NEW_PATH}"

pause_step "Restore new ${AGY_NEW_PATH}"
mv "${AGY_OLD_PATH}" "${AGY_NEW_PATH}"
chmod +x "${AGY_BIN_PATH}"

