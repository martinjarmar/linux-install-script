#!/bin/bash

main_info "VSCODE AUTOMATED INSTALLATION"

CODE_ASC_URL="https://packages.microsoft.com/keys/microsoft.asc"
CODE_GPG="${KEYRINGS_PATH}/microsoft.gpg"
CODE_SOURCES="${SOURCELIST_PATH}/vscode.sources"

pause_step "Installing Visual Studio Code from PPA"

# Add the repository
wget -qO- "${CODE_ASC_URL}" | gpg --dearmor -o "${CODE_GPG}"

tee "${CODE_SOURCES}" <<EOF
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64,arm64,armhf
Signed-By: ${CODE_GPG}
EOF

apt update -yq
apt install -y code

