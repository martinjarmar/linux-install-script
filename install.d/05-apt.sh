#!/bin/bash

main_info "APT APPLICATIONS AUTOMATED INSTALLATION"

APT_APPS=(
    "keepass2"
    "doublecmd-gtk"
    "libssh2-1"
)

apt update -yq


pause_step "Starting installation of ${#APT_APPS[@]} applications..."

for APP in "${APT_APPS[@]}"; do
    echo "----------------------------------------"
    echo "Installing: ${APP}"
    echo "----------------------------------------"
    apt install -y "${APP}"
done


