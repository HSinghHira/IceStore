#!/bin/bash
# IceStore start script for Dolibarr. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password, the first admin
#     password, the cron key and the instance key, made on first start.
#     A value set in the app settings wins.
#   - the database settings point Dolibarr at the MariaDB inside this
#     container.
#   - Every other blank variable is dropped, so Dolibarr uses its default.
#   - first start: the database and its user. Upstream's docker-run.sh then
#     creates the tables and the admin account.
#
# Then supervisord runs the database and Dolibarr (svc.sh).
set -euo pipefail

DATA=${ICESTORE_DATA:-/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

mkdir -p "$DATA/mysql"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
ensure_secret ADMIN_PASSWORD_MADE 12
ensure_secret CRON_KEY_MADE 16
ensure_secret INSTANCE_ID_MADE 16

# ---- Dolibarr settings ----
export DOLI_DB_TYPE=mysqli
export DOLI_DB_HOST=127.0.0.1
export DOLI_DB_HOST_PORT=3306
export DOLI_DB_NAME=dolibarr
export DOLI_DB_USER=dolibarr
export DOLI_DB_PASSWORD="$DB_PASSWORD"
export DOLI_INSTALL_AUTO=1
export DOLI_CRON=0
export DOLI_INIT_DEMO=${DOLI_INIT_DEMO:-0}
export DOLI_ADMIN_LOGIN=${DOLI_ADMIN_LOGIN:-admin}
PASSWORD_SET=
if [ -n "${DOLI_ADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; else DOLI_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD_MADE); fi
export DOLI_ADMIN_PASSWORD
[ -n "${DOLI_CRON_KEY:-}" ] || DOLI_CRON_KEY=$(secret CRON_KEY_MADE)
export DOLI_CRON_KEY
# Dolibarr encrypts some stored values with this key: it must never change.
export DOLI_INSTANCE_UNIQUE_ID=$(secret INSTANCE_ID_MADE)
# Dolibarr takes its address from the browser; this is only the fallback.
export DOLI_URL_ROOT=${DOLI_URL_ROOT:-http://localhost}
# The image sets PHP_INI_DATE_TIMEZONE=UTC; follow ZimaOS's time zone instead.
if [ -n "${TZ:-}" ] && [ "${PHP_INI_DATE_TIMEZONE:-UTC}" = UTC ]; then export PHP_INI_DATE_TIMEZONE=$TZ; fi

# ---- every other blank variable: Dolibarr's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: DOLI_ADMIN_LOGIN=$DOLI_ADMIN_LOGIN DOLI_URL_ROOT=$DOLI_URL_ROOT"
  exit 0
fi

# ---- folders ----
mkdir -p /var/www/documents /var/www/html/custom
chown -R www-data:www-data /var/www/documents /var/www/html/custom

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
CREATE DATABASE IF NOT EXISTS dolibarr CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'dolibarr'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'dolibarr'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON dolibarr.* TO 'dolibarr'@'127.0.0.1';
GRANT ALL PRIVILEGES ON dolibarr.* TO 'dolibarr'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready (Dolibarr adds its tables next, a minute or two)"
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7182")"
cred_add USERNAME "$DOLI_ADMIN_LOGIN"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in DOLI_ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$DOLI_ADMIN_PASSWORD"
  cred_note "Also saved in /DATA/AppData/dolibarr/icestore/secrets.env (ADMIN_PASSWORD_MADE)"
fi
cred_note "Used only for the first install; change the password later in Dolibarr (Users & Groups)."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
