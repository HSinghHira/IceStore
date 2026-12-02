#!/bin/bash
# IceStore start script for Snipe-IT. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point Snipe-IT at the MariaDB inside this container.
#   - Every other blank variable is dropped, so Snipe-IT uses its default.
#   - first start: the database and its user.
#
# Then supervisord runs the database and Snipe-IT (svc.sh).
set -euo pipefail

DATA=/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD
ensure_b64 APP_KEY_RAW 32
[ -n "${APP_KEY_RAW:-}" ] || APP_KEY_RAW=$(secret APP_KEY_RAW)
export APP_KEY_RAW

# ---- Snipe-IT settings ----
if [ -z "${APP_KEY:-}" ]; then APP_KEY="base64:${APP_KEY_RAW}"; fi
export APP_KEY
export DB_CONNECTION=mysql
export DB_HOST=127.0.0.1
export DB_PORT=3306
export DB_DATABASE=snipe_it
export DB_USERNAME=snipe_it
export DB_PASSWORD
APP_URL=${APP_URL:-http://[ZIMAOS-IP-ADDRESS]:7094}
case $APP_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "APP_URL is still $APP_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7094. Until then links Snipe-IT makes point at localhost."
    APP_URL=${APP_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export APP_URL

# ---- every other blank variable: Snipe-IT's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- database ----
chown -R mysql:mysql "$DATA/mysql"
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket \
    --skip-test-db > /dev/null
  mkdir -p /run/mysqld
  chown mysql:mysql /run/mysqld
  setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --datadir="$DATA/mysql" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE IF NOT EXISTS snipe_it CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'snipe_it'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'snipe_it'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON snipe_it.* TO 'snipe_it'@'127.0.0.1';
GRANT ALL PRIVILEGES ON snipe_it.* TO 'snipe_it'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
