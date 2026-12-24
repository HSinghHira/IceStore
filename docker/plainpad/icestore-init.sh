#!/bin/bash
# IceStore start script for Plainpad. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and the admin password,
#     made on the first start. An ADMIN_PASSWORD you set wins on the first
#     start.
#   - /data/plainpad.env: Plainpad's .env from the last start (its APP_KEY),
#     put back before upstream's entrypoint runs.
#   - first start: MariaDB's data folder, the plainpad database and user.
#
# Then supervisord runs MariaDB, Plainpad (upstream's entrypoint, which
# migrates and starts Apache) and the one-shot admin password swap.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql" /run/mysqld
chown mysql:mysql "$DATA/mysql" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
ensure_secret ADMIN_PASSWORD_GEN 9
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_GEN)

export DB_HOST=127.0.0.1 DB_NAME=plainpad DB_USERNAME=plainpad DB_PASSWORD ADMIN_PASSWORD
[ -n "${BASE_URL:-}" ] || export BASE_URL=http://localhost:7964

if [ -s "$DATA/plainpad.env" ]; then
  cp "$DATA/plainpad.env" /var/www/html/.env
  chown www-data:www-data /var/www/html/.env
fi

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --no-defaults --user=mysql --datadir="$DATA/mysql" \
    --auth-root-authentication-method=socket --skip-test-db > /dev/null
  mariadbd --no-defaults --user=mysql --datadir="$DATA/mysql" --skip-networking \
    --socket=/run/mysqld/mysqld.sock --pid-file=/run/mysqld/mysqld.pid &
  i=0
  until mariadb-admin --no-defaults --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
    i=$((i + 1)); [ "$i" -le 60 ] || { log "MariaDB did not start"; exit 1; }
    sleep 1
  done
  mariadb --no-defaults --socket=/run/mysqld/mysqld.sock -uroot <<SQL
CREATE DATABASE IF NOT EXISTS plainpad CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'plainpad'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'plainpad'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON plainpad.* TO 'plainpad'@'127.0.0.1';
GRANT ALL PRIVILEGES ON plainpad.* TO 'plainpad'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --no-defaults --socket=/run/mysqld/mysqld.sock -uroot shutdown
  wait || true
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
