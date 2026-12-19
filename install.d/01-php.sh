#!/bin/bash

main_info "AUTOMATED PHP INSTALLATION & CONFIGURATION"

set_ini_directive() {
    local key="$1"
    local value="$2"
    local ini_file="$3"

    if grep -qE "^\s*;?\s*${key}\s*=" "$ini_file"; then
        sed -i -E "s/^\s*;?\s*${key}\s*=.*/${key} = ${value}/" "$ini_file"
    else
        echo "${key} = ${value}" >> "$ini_file"
    fi
}

# Key-Value pairs for php.ini directives
declare -A PHP_INI_SETTINGS=(
    ["max_execution_time"]="120"
    ["max_input_time"]="120"
    ["memory_limit"]="2048M"
    ["max_input_vars"]="3000"
    ["upload_max_filesize"]="128M"
    ["post_max_size"]="128M"
)
PHP_INDEX_PHP="${DOCUMENT_ROOT}/index.php"


pause_step "Installing PHP and Apache PHP module"
apt-get update -y
apt-get install -y php libapache2-mod-php php-cli

verify_step "Checking installed PHP version and Apache PHP module..."
php -v
apache2ctl -M | grep php


pause_step "Adding index.php with phpinfo()"
mkdir -p "${DOCUMENT_ROOT}"
cat > "${PHP_INDEX_PHP}" <<EOF
<?php
phpinfo();
?>
EOF

verify_step "Checking index.php file creation..."
ls -l "${PHP_INDEX_PHP}"
cat "${PHP_INDEX_PHP}"


pause_step "Updating php.ini configuration parameters"
PHP_INI_FILES=$(find /etc/php/ -name "php.ini")
if [ -z "$PHP_INI_FILES" ]; then
    echo "[ERROR] No php.ini configuration files found under /etc/php/"
    exit 1
fi

for INI in $PHP_INI_FILES; do
    echo "Updating settings in: $INI"
    for key in "${!PHP_INI_SETTINGS[@]}"; do
        set_ini_directive "$key" "${PHP_INI_SETTINGS[$key]}" "$INI"
    done
done

verify_step "Confirming modified directives in php.ini files..."
PHP_GREP_PATTERN=$(IFS='|'; echo "${!PHP_INI_SETTINGS[*]}")
for INI in $PHP_INI_FILES; do
    echo "--- Verified Directives in $INI ---"
    grep -E "^\s*(${PHP_GREP_PATTERN})\s*=" "$INI"
done


pause_step "Restarting Apache web server and performing final verification"
systemctl restart apache2


# ################################################################################
final_info "FINAL SYSTEM VERIFICATION"

echo -e "\nInstalled PHP Version:"
php -v | head -n 1

echo -e "\nApache Service Status:"
systemctl is-active apache2

echo -e "\nVerification of index.php execution via Curl:"
curl -s http://localhost/index.php | grep -i "<title>phpinfo()</title>" || curl -s http://localhost/index.php | head -n 10

echo -e "\nLoaded PHP CLI Directive Values:"
for key in "${!PHP_INI_SETTINGS[@]}"; do
    php -r "echo '$key = ' . ini_get('$key') . \"\n\";"
done

echo -e "\n[SUCCESS] PHP installation and configuration completed successfully!"
