#!/bin/bash

main_info "GOOGLE ANTIGRAVITY AUTOMATED INSTALLATION"

read -r -p "Enter AGY_TAR_URL: " AGY_TAR_URL
if [[ -z "${AGY_TAR_URL}" ]]; then
    echo "[ERROR] AGY_TAR_URL cannot be empty." >&2
    exit 1
fi
AGY_ICON_URL="https://antigravity.google/assets/image/antigravity-logo.png"
AGY_INSTALL_DIR="/opt"
AGY_BIN_PATH="${AGY_INSTALL_DIR}/antigravity/antigravity"
AGY_LOCAL_BIN_PATH="/usr/local/bin/antigravity"
AGY_ICON_PATH="${AGY_INSTALL_DIR}/antigravity/antigravity.png"
AGY_DESKTOP_FILE="/usr/share/applications/antigravity.desktop"


pause_step "Downloading newest tar archive and extracting into ${AGY_INSTALL_DIR}"
mkdir -p "${AGY_INSTALL_DIR}"

TMP_DIR=$(mktemp -d)
echo "Downloading release archive from ${AGY_TAR_URL}..."
wget -q "${AGY_TAR_URL}" -O "${TMP_DIR}/antigravity-latest.tar.gz" 2>/dev/null

tar -xzf "${TMP_DIR}/antigravity-latest.tar.gz" -C "${AGY_INSTALL_DIR}"
mv "${AGY_INSTALL_DIR}/Antigravity-x64" "${AGY_INSTALL_DIR}/antigravity"
rm -rf "${TMP_DIR}"

ln -sf "${AGY_BIN_PATH}" "${AGY_LOCAL_BIN_PATH}"
chmod +x "${AGY_BIN_PATH}"

verify_step "Verifying extracted files in ${AGY_INSTALL_DIR}..."
ls -la "${AGY_BIN_PATH}"
ls -la "${AGY_LOCAL_BIN_PATH}"


pause_step "Setting up application icon in ${AGY_ICON_PATH}"
wget -q "${AGY_ICON_URL}" -O "${AGY_ICON_PATH}" 2>/dev/null

verify_step "Confirming icon existence and file details..."
ls -l "${AGY_ICON_PATH}"


pause_step "Creating Desktop Entry at ${AGY_DESKTOP_FILE}"
cat <<EOF > "${AGY_DESKTOP_FILE}"
[Desktop Entry]
Version=2.0
Type=Application
Name=Google Antigravity 2.0
Comment=Google Antigravity Desktop Application
Exec=${AGY_LOCAL_BIN_PATH} --no-sandbox
Icon=${AGY_ICON_PATH}
Terminal=false
Categories=Development;
EOF

chmod 644 "${AGY_DESKTOP_FILE}"
update-desktop-database /usr/share/applications

verify_step "Checking desktop file contents and permissions..."
ls -l "${AGY_DESKTOP_FILE}"
cat "${AGY_DESKTOP_FILE}"


# ################################################################################
final_info "FINAL SYSTEM VERIFICATION"

echo -e "\nInstallation Directory Status:"
ls -ld "${AGY_INSTALL_DIR}"

echo -e "\nInstalled Binary Verification:"
ls -la "${AGY_INSTALL_DIR}/antigravity"

echo -e "\nDesktop Shortcut Verification:"
if [ -f "${AGY_DESKTOP_FILE}" ]; then
    echo "Desktop shortcut created successfully at ${AGY_DESKTOP_FILE}"
fi

echo -e "\n[SUCCESS] Google Antigravity installed and configured successfully!"
