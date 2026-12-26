#!/bin/bash
# IceStore start script for FreeScout. Runs as root on every start, then
# hands over to the image's own init (s6):
#
#   - /data/secrets.env: the database password and the first admin's
#     password, made on first start. The image makes the admin on an empty
#     database only (ADMIN_EMAIL, default admin@example.com); the password
#     is shown in the CREDENTIALS box until you change it in FreeScout.
#   - MariaDB in /data/mysql, kept running by a small loop started here,
#     because the image's init waits for the database before it migrates.
#     The image's own data (config, uploads, modules, logs) is in
#     /data/freescout, which it chowns to its web user on every start.
#   - APP_URL comes from PUBLIC_URL (FreeScout writes it into emails and
#     links). While it still has [ZIMAOS-IP-ADDRESS], localhost is used and
#     the log says what to do.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PORT=7496
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql" "$DATA/freescout/logs" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD 12
umask 022
DB_PASS=$(secret DB_PASSWORD)
export DB_TYPE=mariadb DB_HOST=127.0.0.1 DB_PORT=3306 DB_NAME=freescout DB_USER=freescout DB_PASS
export ADMIN_PASS=$(secret ADMIN_PASSWORD)
export ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
# The image owns its data folder and chowns all of it to its web user on
# every start, so it gets a folder of its own, next to MariaDB's.
export DATA_PATH=$DATA/freescout/ LOG_PATH=$DATA/freescout/logs
[ -n "${TIMEZONE:-}" ] || export TIMEZONE=${TZ:-UTC}

PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:$PORT}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. Links in emails use it."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export APP_URL=${PUBLIC_URL%/}

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

chown root:root "$DATA" "$SECRETS"
chown -R mysql:mysql "$DATA/mysql" /run/mysqld
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
fi
MYSQLD=(mariadbd --no-defaults --user=mysql --datadir="$DATA/mysql" --socket=/run/mysqld/mysqld.sock
        --bind-address=127.0.0.1 --port=3306 --skip-name-resolve
        --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci)
# Restarts MariaDB if it stops; the image's init stops it with the rest of
# the container.
( while true; do "${MYSQLD[@]}" >/dev/null 2>&1; sleep 3; done ) &
for _ in $(seq 120); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS freescout CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'freescout'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';
ALTER USER 'freescout'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON freescout.* TO 'freescout'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

cred_reset
cred_add URL "$(cred_url "$APP_URL")/login"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASS"
cred_note "This is the first admin's password, made for your install. Change it in FreeScout under your profile."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1/login &

exec "$@"
