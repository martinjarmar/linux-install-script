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

CODENAME=$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
TARGET_USER="${SUDO_USER:-$USER}"
SCRIPTS_DIR="./install.d"
KEYRINGS_PATH="/etc/apt/keyrings"
SOURCELIST_PATH="/etc/apt/sources.list.d"
DOCUMENT_ROOT="/var/www/html"

pause_step "Install common utilities"
apt update -yq
apt install -y wget curl tar gnupg ca-certificates unzip

verify_step "Checking installed utility versions..."
wget --version | head -n 1
curl --version | head -n 1
tar --version | head -n 1
gpg --version | head -n 1
unzip -v | head -n 1

for script in "${SCRIPTS_DIR}"/*.sh; do
    # Skip loop if no .sh files exist
    [ -f "$script" ] || continue

    # Prompt the user for input
    echo ""
    read -r -p "Source script '$(basename "$script")'? [y/N]: " response

    # Check response (accepts y, Y, yes, YES)
    case "$response" in
        [yY][eE][sS]|[yY])
            echo -e "--> Sourcing $script...\n"
            source "$script"
            ;;
        *)
            echo -e "--> Skipping $script...\n"
            ;;
    esac    
done

apt clean -y
apt autoremove -y

main_info "PLEASE RESTART YOUR SYSTEM!"
