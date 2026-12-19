#!/bin/bash

main_info "AUTOMATED APACHE INSTALLATION & CONFIGURATION"

APACHE_DIR_CONF="/etc/apache2/mods-available/dir.conf"
APACHE_PORTS_CONF="/etc/apache2/ports.conf"
APACHE_SSL_CRT="/etc/ssl/certs/apache-selfsigned.crt"
APACHE_SSL_KEY="/etc/ssl/private/apache-selfsigned.key"


pause_step "Installing Apache Web Server..."
apt update -yq
apt install -y apache2 openssl

verify_step "Checking installed Apache version..."
apache2 -v


pause_step "Prioritizing 'index.php' in dir.conf..."

if [ -f "${APACHE_DIR_CONF}" ]; then
    # Replaces 'DirectoryIndex index.html ...' to put 'index.php' first
    sudo sed -i 's/index\.php //g' "${APACHE_DIR_CONF}"
    sudo sed -i 's/DirectoryIndex /DirectoryIndex index.php /' "${APACHE_DIR_CONF}"
    echo "Updated DirectoryIndex order in ${APACHE_DIR_CONF}"
else
    echo "Creating custom dir.conf entry..."
    cat > "${APACHE_DIR_CONF}"<<EOF 
<IfModule mod_dir.c>
    DirectoryIndex index.php index.html index.cgi index.pl index.xhtml index.htm
</IfModule>
EOF
fi

a2enmod dir

verify_step "Verifying dir.conf priority..."
cat "${APACHE_DIR_CONF}"


pause_step "Ensuring Apache listens on ports 80, 8080, and 443..."

if ! grep -q "Listen 8080" "${APACHE_PORTS_CONF}"; then
    echo "Listen 8080" >> "${APACHE_PORTS_CONF}"
    echo "Added 'Listen 8080' to ${APACHE_PORTS_CONF}"
fi

verify_step "Checking Apache ports configuration..."
grep -E "Listen (80|8080|443)" "${APACHE_PORTS_CONF}"


pause_step "Enabling SSL module and creating self-signed SSL certificate..."
a2enmod ssl

if [ ! -f "${APACHE_SSL_CRT}" ]; then
    openssl req -x509 -nodes -days 36500 -newkey rsa:2048 \
        -keyout "${APACHE_SSL_KEY}" \
        -out "${APACHE_SSL_CRT}" \
        -subj "/C=US/ST=State/L=City/O=Organization/OU=IT/CN=localhost"
    echo "Generated self-signed certificate at ${APACHE_SSL_CRT}"
fi

chmod 755 /etc/ssl/private/

verify_step "Confirming SSL certificate and key presence..."
ls -l "${APACHE_SSL_CRT}" "${APACHE_SSL_KEY}"


pause_step "Setting up Virtual Hosts for ports 80, 8080, and 443..."
# Create document root directories and sample index files
mkdir -p "${DOCUMENT_ROOT}"

echo "<h1>Virtual Host</h1>" > "${DOCUMENT_ROOT}/index.html"

# VHost 1: Port 80
cat > /etc/apache2/sites-available/000-localhost-80.conf <<EOF
<VirtualHost *:80>
    ServerName localhost
    DocumentRoot ${DOCUMENT_ROOT}
    
    <Directory ${DOCUMENT_ROOT}>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog \${APACHE_LOG_DIR}/localhost-80_error.log
    CustomLog \${APACHE_LOG_DIR}/localhost-80_access.log combined
</VirtualHost>
EOF

# VHost 2: Port 8080
cat > /etc/apache2/sites-available/001-localhost-8080.conf <<EOF
<VirtualHost *:8080>
    ServerName localhost
    DocumentRoot ${DOCUMENT_ROOT}
    
    <Directory ${DOCUMENT_ROOT}>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog \${APACHE_LOG_DIR}/localhost-8080_error.log
    CustomLog \${APACHE_LOG_DIR}/localhost-8080_access.log combined
</VirtualHost>
EOF

# VHost 3: Port 443 (SSL)
cat > /etc/apache2/sites-available/002-localhost-443.conf <<EOF
<VirtualHost *:443>
    ServerName localhost
    DocumentRoot ${DOCUMENT_ROOT}

    SSLEngine on
    SSLCertificateFile ${APACHE_SSL_CRT}
    SSLCertificateKeyFile ${APACHE_SSL_KEY}

    <Directory ${DOCUMENT_ROOT}>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog \${APACHE_LOG_DIR}/localhost-443_error.log
    CustomLog \${APACHE_LOG_DIR}/localhost-443_access.log combined
</VirtualHost>
EOF

# Enable the new virtual hosts
a2ensite 000-localhost-80.conf
a2ensite 001-localhost-8080.conf
a2ensite 002-localhost-443.conf

verify_step "Checking site files created in sites-available..."
ls -l /etc/apache2/sites-available/*.conf


pause_step "Disabling default virtual host configurations..."
a2dissite 000-default.conf 2>/dev/null || true
a2dissite default-ssl.conf 2>/dev/null || true

verify_step "Listing active symlinks in sites-enabled..."
ls -l /etc/apache2/sites-enabled/


pause_step "Enabling mod_rewrite..."
a2enmod rewrite

verify_step "Checking if rewrite module is enabled..."
apache2ctl -M | grep rewrite


pause_step "Creating /etc/apache2/conf-available/servername.conf..."
echo "ServerName localhost" > /etc/apache2/conf-available/servername.conf

verify_step "Verifying contents of servername.conf..."
cat /etc/apache2/conf-available/servername.conf


pause_step "Enabling servername configuration snippet using a2enconf..."
a2enconf servername

verify_step "Confirming active symlink in conf-enabled..."
ls -l /etc/apache2/conf-enabled/servername.conf


pause_step "Validating configuration syntax and restarting Apache..."
echo "Change directory permissions:"
chown -R www-data:www-data "${DOCUMENT_ROOT}"
chmod -R 755 "${DOCUMENT_ROOT}"

verify_step "Running apache2ctl configtest..."
apache2ctl configtest

systemctl restart apache2


# ################################################################################
final_info "FINAL SYSTEM VERIFICATION"

# Print Apache Version
echo -e "\n[1] Apache Version:"
apache2 -v | head -n 2

# Check Apache Service Status
echo -e "\n[2] Apache Service Status:"
systemctl is-active apache2

# Check Listening Ports
echo -e "\n[3] Active Listening Ports (80, 8080, 443):"
ss -tulpn | grep apache2 || netstat -tulpn | grep apache2

# HTTP Response Verification for all Virtual Hosts
echo -e "\n[4] Testing HTTP Responses via Curl:"

echo "--> Port 80:"
curl -s http://localhost:80 | head -n 1

echo "--> Port 8080:"
curl -s http://localhost:8080 | head -n 1

echo "--> Port 443 (SSL):"
curl -s -k https://localhost:443 | head -n 1

echo -e "\n[SUCCESS] Installation and configuration completed successfully!"
