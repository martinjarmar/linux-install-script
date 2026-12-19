#!/bin/bash

main_info "FLATPAK APPLICATIONS AUTOMATED INSTALLATION"

# Ensure the Flathub repository is enabled
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

FLATPAK_APPS=(
    "com.spotify.Client"
    "org.videolan.VLC"
    "com.jetbrains.IntelliJ-IDEA-Ultimate"
    "com.google.Chrome"
    "app.zen_browser.zen"
    "org.Filezillaproject.Filezilla"
    "org.pgadmin.pgadmin4"
    "io.freetubeapp.FreeTube"
    "com.anydesk.Anydesk"
)


pause_step "Starting installation of ${#FLATPAK_APPS[@]} Flatpak applications..."

# Iterate through the array and install each app without interactive prompts
for APP in "${FLATPAK_APPS[@]}"; do
    echo "----------------------------------------"
    echo "Installing: ${APP}"
    echo "----------------------------------------"
    flatpak install -y flathub "${APP}"
done
