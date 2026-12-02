#!/bin/bash
# IceStore start script for EspoCRM. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point EspoCRM at the MariaDB inside this container.
#   - Every other blank variable is dropped, so EspoCRM uses its default.
#   - first start: the database and its user.
#
# Then supervisord runs the database and EspoCRM (svc.sh).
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
ensure_secret ADMIN_PASSWORD_MADE 32
[ -n "${ADMIN_PASSWORD_MADE:-}" ] || ADMIN_PASSWORD_MADE=$(secret ADMIN_PASSWORD_MADE)
export ADMIN_PASSWORD_MADE


# ---- EspoCRM settings ----
export ESPOCRM_DATABASE_PLATFORM=Mysql
export ESPOCRM_DATABASE_HOST=127.0.0.1
export ESPOCRM_DATABASE_PORT=3306
export ESPOCRM_DATABASE_USER=espocrm
export ESPOCRM_DATABASE_PASSWORD="$DB_PASSWORD"
export ESPOCRM_DATABASE_NAME=espocrm
export ESPOCRM_ADMIN_USERNAME=${ESPOCRM_ADMIN_USERNAME:-admin}
PASSWORD_SET=
if [ -n "${ESPOCRM_ADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; else ESPOCRM_ADMIN_PASSWORD=${ADMIN_PASSWORD_MADE:0:20}; fi
export ESPOCRM_ADMIN_PASSWORD
ESPOCRM_SITE_URL=${ESPOCRM_SITE_URL:-http://[ZIMAOS-IP-ADDRESS]:7095}
case $ESPOCRM_SITE_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "ESPOCRM_SITE_URL is still $ESPOCRM_SITE_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7095. Until then EspoCRM only loads at http://localhost:7095."
    ESPOCRM_SITE_URL=${ESPOCRM_SITE_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export ESPOCRM_SITE_URL

# ---- every other blank variable: EspoCRM's default ----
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
CREATE DATABASE IF NOT EXISTS espocrm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'espocrm'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'espocrm'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON espocrm.* TO 'espocrm'@'127.0.0.1';
GRANT ALL PRIVILEGES ON espocrm.* TO 'espocrm'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "$ESPOCRM_SITE_URL")"
cred_add USERNAME "$ESPOCRM_ADMIN_USERNAME"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in ESPOCRM_ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$ESPOCRM_ADMIN_PASSWORD"
fi
cred_note "EspoCRM uses these on the first install only; change the password later in EspoCRM."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
