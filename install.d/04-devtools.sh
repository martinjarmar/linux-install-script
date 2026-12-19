#!/bin/bash

main_info "AUTOMATED COMPOSER, GIT, JAVA & NVM/NODE INSTALLATION"

pause_step "Installing Composer via curl into /usr/bin/composer"
curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/bin --filename=composer

verify_step "Checking installed Composer version..."
composer --version


pause_step "Installing Git from git-core repository"
# GIT_PPA="/etc/apt/sources.list.d/git-core-ppa.list"
# GIT_KEY="/etc/apt/trusted.gpg.d/git-core-ppa.asc"
# echo "deb https://ppa.launchpadcontent.net/git-core/ppa/ubuntu ${CODENAME} main" >> "${GIT_PPA}"
# echo "deb-src https://ppa.launchpadcontent.net/git-core/ppa/ubuntu ${CODENAME} main" >> "${GIT_PPA}"
# wget -qO- "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0xE1DD270288B4E6030699E45FA1715D88E1DF1F24" | tee "${GIT_KEY}"
add-apt-repository ppa:git-core/ppa
apt update -yq
apt install -y git

verify_step "Checking installed Git version and source repository..."
git --version
apt-cache policy git


pause_step "Installing OpenJDK 25 JDK from standard repository"
apt update -yq
apt install -y openjdk-25-jdk

verify_step "Checking Java runtime and compiler versions..."
java -version
javac -version


pause_step "Installing NVM as normal user (${TARGET_USER})"
sudo -u "${TARGET_USER}" bash -c 'curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.8/install.sh | bash'

verify_step "Verifying NVM installation script in user home directory..."
sudo -u "${TARGET_USER}" ls -la "/home/${TARGET_USER}/.nvm/nvm.sh" 2>/dev/null || sudo -u "${TARGET_USER}" bash -c 'ls -la "$HOME/.nvm/nvm.sh"'


pause_step "Installing Node.js version 22 via NVM"
sudo -u "${TARGET_USER}" bash -c '
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    nvm install 22
    nvm use 22
    nvm alias default 22
'

verify_step "Checking Node.js and npm versions..."
sudo -u "${TARGET_USER}" bash -c '
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    node -v
    npm -v
'


# ################################################################################
final_info "FINAL SYSTEM VERIFICATION"

echo -e "\nComposer Version:"
composer --version

echo -e "\nGit Version:"
git --version

echo -e "\nJava Runtime Version:"
java -version 2>&1 | head -n 2

echo -e "\nJava Compiler Version:"
javac -version

echo -e "\nNode.js and NPM Versions (User: ${TARGET_USER}):"
sudo -u "${TARGET_USER}" bash -c '
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    echo -n "Node version: " && node -v
    echo -n "NPM version:  " && npm -v
'
echo -e "\nReopen your terminal for nvm, node and npm to work!"
echo -e "\n[SUCCESS] All components installed and verified successfully!"
