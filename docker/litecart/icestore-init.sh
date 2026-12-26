#!/bin/bash
# IceStore start script for LiteCart. Runs as root, once per start:
#
#   - /data/html: the whole shop. The release is copied in on first start;
#     after that add-ons and updates change it there.
#   - /data/secrets.env: the database password and the admin's first
#     password, made on first start.
#   - MariaDB in /data/mysql with a litecart database and user.
#   - first start: upstream's install/install.php installs the shop (admin
#     user "admin") and removes the install folder. LiteCart follows the
#     address you open it at, so it needs no URL setting.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
WEB=$DATA/html

mkdir -p "$DATA/mysql" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
ensure_secret ADMIN_PASSWORD 8
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- the shop in /data/html ----
if [ ! -f "$WEB/index.php" ]; then
  log "first start: copying LiteCart into $WEB"
  mkdir -p "$WEB"
  cp -a /opt/litecart/. "$WEB/"
fi
if [ ! -L /var/www/html ]; then
  rm -rf /var/www/html
  ln -s "$WEB" /var/www/html
fi
chown -R www-data:www-data "$WEB"
chown -R mysql:mysql "$DATA/mysql" /run/mysqld

# ---- MariaDB: database and user ----
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
fi
setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
  --socket=/run/mysqld/mysqld.sock --bind-address=127.0.0.1 --port=3306 --skip-name-resolve >/dev/null 2>&1 &
for _ in $(seq 120); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS litecart CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS 'litecart'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'litecart'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON litecart.* TO 'litecart'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

# ---- first start: install the shop ----
if [ ! -f "$WEB/includes/config.inc.php" ] && [ -f "$WEB/install/install.php" ]; then
  log "first start: installing LiteCart"
  setpriv --reuid=www-data --regid=www-data --init-groups php "$WEB/install/install.php" \
    --document_root="$WEB" --db_server=127.0.0.1 --db_username=litecart --db_password="$DB_PASSWORD" \
    --db_database=litecart --db_collation=utf8mb4_general_ci --db_table_prefix=lc_ \
    --timezone="${TZ:-UTC}" --username=admin --password="$ADMIN_PASSWORD" \
    ${COUNTRY_CODE:+--country_code="$COUNTRY_CODE"} --cleanup | tail -5
fi
mariadb-admin --socket=/run/mysqld/mysqld.sock -u root shutdown
wait

cred_reset
cred_add URL "$(cred_url "${PUBLIC_URL:-http://localhost:7531}")/admin/"
cred_add USER "admin"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This is the admin's first password, made for your install. Change it in the admin under Users."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &

exec "$@"
