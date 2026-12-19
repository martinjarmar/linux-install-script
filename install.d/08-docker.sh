#!/bin/bash

main_info "DOCKER DESKTOP AUTOMATED INSTALLATION"

DOCKER_URL="https://desktop.docker.com/linux/main/amd64/docker-desktop-amd64.deb"
DOCKER_GPG_URL="https://download.docker.com/linux/ubuntu/gpg"
DOCKER_ASC="${KEYRINGS_PATH}/docker.asc"
DOCKER_SOURCES="${SOURCELIST_PATH}/docker.sources"


pause_step "Remove default docker packages."

apt update -yq
apt remove -y docker.io docker-compose docker-compose-v2 docker-doc podman-docker containerd runc 2>/dev/null || true


pause_step "Set up Docker's package repository."

install -m 0755 -d "${KEYRINGS_PATH}"
curl -fsSL "${DOCKER_GPG_URL}" -o "${DOCKER_ASC}"
chmod a+r "${DOCKER_ASC}"

tee "${DOCKER_SOURCES}" <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${CODENAME}
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: ${DOCKER_ASC}
EOF

apt update -yq

verify_step "Checking GPG key and repository source file..."
ls -l "${DOCKER_ASC}"
cat "${DOCKER_SOURCES}"


pause_step "Downloading and installing Docker Desktop package..."

TMP_DIR=$(mktemp -d)
wget -q "${DOCKER_URL}" -O "${TMP_DIR}/docker.deb" 2>/dev/null
apt install -y "${TMP_DIR}/docker.deb"
rm -rf "${TMP_DIR}"

verify_step "Verifying Docker Desktop package installation status..."
dpkg -s docker-desktop | grep -E 'Status|Version|Package'


pause_step "Add environment variable..."
echo "BUILDX_BAKE_ENTITLEMENTS_FS=0" | tee -a /etc/environment

verify_step "Verifying environment variable is added..."
cat /etc/environment


# ################################################################################
final_info "FINAL SYSTEM VERIFICATION"

echo -e "\nDocker Desktop Package Status:"
dpkg -s docker-desktop | grep -E 'Package|Version|Status'

echo -e "\nDocker Repository File Verification:"
cat "${DOCKER_SOURCES}"

echo -e "\nDocker Executable Verification:"
if command -v docker &>/dev/null; then
    docker --version
elif [ -f /opt/docker-desktop/bin/docker ]; then
    /opt/docker-desktop/bin/docker --version
else
    ls -la /usr/bin/docker* /opt/docker-desktop/bin/ 2>/dev/null
fi


echo -e "\n[SUCCESS] Docker Desktop installed and verified successfully!"

