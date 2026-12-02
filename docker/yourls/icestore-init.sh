#!/bin/bash
# IceStore start script for YOURLS. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point YOURLS at the MariaDB inside this container.
#   - Every other blank variable is dropped, so YOURLS uses its default.
#   - first start: the database and its user.
#
# Then supervisord runs the database and YOURLS (svc.sh).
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


# ---- YOURLS settings ----
export YOURLS_DB_HOST=127.0.0.1
export YOURLS_DB_USER=yourls
export YOURLS_DB_PASS="$DB_PASSWORD"
export YOURLS_DB_NAME=yourls
YOURLS_SITE=${YOURLS_SITE:-http://[ZIMAOS-IP-ADDRESS]:7090}
case $YOURLS_SITE in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "YOURLS_SITE is still $YOURLS_SITE: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP or your short domain in the app settings. Until then short links point at localhost."
    YOURLS_SITE=${YOURLS_SITE//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export YOURLS_SITE
export YOURLS_USER=${YOURLS_USER:-admin}
PASSWORD_SET=
if [ -n "${YOURLS_PASS:-}" ]; then PASSWORD_SET=1; else YOURLS_PASS=${ADMIN_PASSWORD_MADE:0:20}; fi
export YOURLS_PASS

# ---- every other blank variable: YOURLS's default ----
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
CREATE DATABASE IF NOT EXISTS yourls CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'yourls'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'yourls'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON yourls.* TO 'yourls'@'127.0.0.1';
GRANT ALL PRIVILEGES ON yourls.* TO 'yourls'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7090/admin/")"
cred_add USERNAME "$YOURLS_USER"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in YOURLS_PASS)"
else
  cred_add PASSWORD "$YOURLS_PASS"
fi
cred_note "Open /admin/ once and click Install YOURLS to make the tables."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
