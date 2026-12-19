#!/bin/bash

main_info "AUTOMATED POSTGRESQL INSTALLATION & CONFIG"

PG_DB_TEST_PHP="${DOCUMENT_ROOT}/db_test.php"


pause_step "Installing PostgreSQL, contributed utilities, PHP PostgreSQL modules"
apt-get update -y
apt-get install -y postgresql postgresql-contrib php-pgsql php-pdo-pgsql

verify_step "Checking installed PostgreSQL version and PHP PostgreSQL extensions..."
psql --version
php -m | grep -i pgsql


pause_step "Configuring PostgreSQL port to 5433"
PG_CONF=$(find /etc/postgresql/ -name "postgresql.conf" | head -n 1)

if [ -z "${PG_CONF}" ]; then
    echo "[ERROR] postgresql.conf file not found."
    exit 1
fi

sed -i -E "s/^\s*port\s*=\s*[0-9]+/port = 5433/" "${PG_CONF}"

verify_step "Verifying port directive in ${PG_CONF}..."
grep -E "^\s*port\s*=" "${PG_CONF}"


pause_step "Setting password for 'postgres' user and verifying authentication"
systemctl restart postgresql

sudo -u postgres psql -p 5433 -c "ALTER USER postgres WITH PASSWORD 'aaaaa';"

verify_step "Verifying that password was updated properly..."
PGPASSWORD='aaaaa' psql -h 127.0.0.1 -p 5433 -U postgres -d postgres -c "SELECT 'Password successfully verified' AS status;"


pause_step "Configuring pg_hba.conf for localhost password authentication"
PG_HBA=$(find /etc/postgresql/ -name "pg_hba.conf" | head -n 1)

if [ -z "${PG_HBA}" ]; then
    echo "[ERROR] pg_hba.conf file not found."
    exit 1
fi

cp "${PG_HBA}" "${PG_HBA}.bak"

sed -i -E 's/^(\s*local\s+all\s+all\s+)\S+/\1scram-sha-256/' "${PG_HBA}"
sed -i -E 's/^(\s*host\s+all\s+all\s+127\.0\.0\.1\/32\s+)\S+/\1scram-sha-256/' "${PG_HBA}"
sed -i -E 's/^(\s*host\s+all\s+all\s+::1\/128\s+)\S+/\1scram-sha-256/' "${PG_HBA}"

if ! grep -qE "host\s+all\s+all\s+127\.0\.0\.1\/32" "${PG_HBA}"; then
    echo "host    all             all             127.0.0.1/32            scram-sha-256" >> "${PG_HBA}"
fi

if ! grep -qE "host\s+all\s+all\s+::1\/128" "${PG_HBA}"; then
    echo "host    all             all             ::1/128                 scram-sha-256" >> "${PG_HBA}"
fi

verify_step "Checking active authentication rules in ${PG_HBA}..."
grep -E "^\s*(local|host)" "${PG_HBA}"


pause_step "Creating PHP database connection test script in ${PG_DB_TEST_PHP}"
mkdir -p "${DOCUMENT_ROOT}"

cat > "${PG_DB_TEST_PHP}" <<'EOF'
<?php
$host = '127.0.0.1';
$port = '5433';
$dbname = 'postgres';
$username = 'postgres';
$password = 'aaaaa';

$dsn = "pgsql:host=$host;port=$port;dbname=$dbname";

try {
    $pdo = new PDO($dsn, $username, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION
    ]);
    echo "SUCCESS: PostgreSQL Database Connection Established!";
} catch (PDOException $e) {
    echo "FAILURE: Connection error - " . $e->getMessage();
}
?>
EOF

verify_step "Checking created PHP test script..."
ls -l "${PG_DB_TEST_PHP}"
cat "${PG_DB_TEST_PHP}"


pause_step "Restarting PostgreSQL and Apache services"
systemctl restart postgresql
systemctl restart apache2


# ################################################################################
final_info "FINAL SYSTEM VERIFICATION"

echo -e "\nPostgreSQL Version:"
psql --version

echo -e "\nService Statuses:"
echo -n "PostgreSQL Status: " && systemctl is-active postgresql
echo -n "Apache Status:     " && systemctl is-active apache2

echo -e "\nActive Listening Port Verification (5433):"
ss -tulpn | grep 5433 || netstat -tulpn | grep 5433

echo -e "\nTesting Direct psql Connection on Port 5433:"
PGPASSWORD='aaaaa' psql -h 127.0.0.1 -p 5433 -U postgres -d postgres -c "\conninfo"

echo -e "\nTesting PHP PostgreSQL Database Connection via Curl:"
curl -s http://localhost/db_test.php
echo ""

echo -e "\n[SUCCESS] PostgreSQL installation, configuration, and PHP integration completed successfully!"
