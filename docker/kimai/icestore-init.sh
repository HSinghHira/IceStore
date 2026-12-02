#!/bin/bash
# IceStore start script for Kimai. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point Kimai at the MariaDB inside this container.
#   - Every other blank variable is dropped, so Kimai uses its default.
#   - first start: the database and its user.
#
# Then supervisord runs the database and Kimai (svc.sh).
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


# ---- Kimai settings ----
MARIADB_VERSION=$(mariadbd --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+-MariaDB' | head -1)
export DATABASE_URL="mysql://kimai:${DB_PASSWORD}@127.0.0.1:3306/kimai?charset=utf8mb4&serverVersion=${MARIADB_VERSION:-10.11.0-MariaDB}"
export ADMINMAIL=${ADMINMAIL:-admin@example.com}
PASSWORD_SET=
if [ -n "${ADMINPASS:-}" ]; then PASSWORD_SET=1; else ADMINPASS=${ADMIN_PASSWORD_MADE:0:20}; fi
export ADMINPASS

# ---- every other blank variable: Kimai's default ----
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
CREATE DATABASE IF NOT EXISTS kimai CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'kimai'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'kimai'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON kimai.* TO 'kimai'@'127.0.0.1';
GRANT ALL PRIVILEGES ON kimai.* TO 'kimai'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7093")"
cred_add USERNAME "admin  (or $ADMINMAIL)"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in ADMINPASS)"
else
  cred_add PASSWORD "$ADMINPASS"
fi
cred_note "Kimai makes this admin on the first start only; change the password later in Kimai."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
