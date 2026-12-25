#!/bin/bash
# InvoicePlane start script for IceStore.
#   - /data/state/secrets.env keeps the database password, the encryption key
#     and the admin password (made once).
#   - First start: a new MariaDB in /data/mariadb with the invoiceplane
#     database and user (upstream's compose uses the mariadb image for this).
#   - uploads and storage live in /data (filled from the release once).
#   - Then supervisord starts MariaDB and upstream's entrypoint.sh, which
#     writes ipconfig.php from the variables below, runs the migrations, makes
#     the admin (DEFAULT_ADMIN_*) on an empty database and starts Apache.
set -eu
DATA=/data
STATE=$DATA/state
SECRETS=$STATE/secrets.env
WEB=/var/www/html
. /usr/local/lib/icestore/lib.sh
export LOG_TAG=icestore

mkdir -p "$STATE" "$DATA/mariadb" /run/mysqld
(umask 077; touch "$SECRETS")
ensure_secret DB_PASSWORD 16
ensure_b64 ENCRYPTION_KEY 32
ensure_secret ADMIN_PASSWORD 10
DB_PASSWORD=$(secret DB_PASSWORD)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

for d in uploads storage; do
  keep="$DATA/$d"
  mkdir -p "$keep"
  if [ -z "$(ls -A "$keep" 2>/dev/null)" ]; then cp -a "/opt/invoiceplane/$d/." "$keep/"; fi
  if [ ! -L "$WEB/$d" ]; then rm -rf "${WEB:?}/$d"; ln -s "$keep" "$WEB/$d"; fi
  chown -R www-data:www-data "$keep"
done

chown -R mysql:mysql "$DATA/mariadb" /run/mysqld
if [ ! -d "$DATA/mariadb/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mariadb" --auth-root-authentication-method=socket >/dev/null
  setpriv --reuid=mysql --regid=mysql --init-groups /usr/sbin/mariadbd --datadir="$DATA/mariadb" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 1 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE invoiceplane CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER 'invoiceplane'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL ON invoiceplane.* TO 'invoiceplane'@'127.0.0.1';
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait
fi

# Read by upstream's entrypoint.sh. Every other setting in its list
# (ENABLE_DEBUG, SESS_*, LEGACY_CALCULATION, PASSWORD_RESET_*, SUMEX_*,
# CUSTOM_*_TEMPLATES_*, ...) passes straight through from the app settings.
export IP_URL="${PUBLIC_URL:-auto}"
export DB_HOSTNAME=127.0.0.1 DB_USERNAME=invoiceplane DB_DATABASE=invoiceplane DB_PORT=3306
export DB_PASSWORD
export ENCRYPTION_KEY="$(secret ENCRYPTION_KEY)"
export DEFAULT_ADMIN_EMAIL="${DEFAULT_ADMIN_EMAIL:-admin@localhost}"
export DEFAULT_ADMIN_NAME="${DEFAULT_ADMIN_NAME:-admin}"
export DEFAULT_ADMIN_PASSWORD="$ADMIN_PASSWORD"

cred_reset
cred_add "Email" "$DEFAULT_ADMIN_EMAIL"
cred_add "Password" "$ADMIN_PASSWORD"
cred_note "This sign-in is made on the first start only. Change the password in InvoicePlane."

chown www-data "/proc/$$/fd/1" "/proc/$$/fd/2"
exec /usr/bin/supervisord -n -c /etc/supervisor/invoiceplane.conf
