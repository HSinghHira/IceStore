#!/bin/bash
# IceStore start script for Akaunting. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point Akaunting at the MariaDB inside this container.
#   - Every other blank variable is dropped, so Akaunting uses its default.
#   - first start: the database and its user.
#
# Then supervisord runs the database and Akaunting (svc.sh).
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


# ---- Akaunting settings ----
# Akaunting keeps its install state in .env; keep that file in /icestore
# so it survives updates (the image's own .env is the starting copy).
[ -s "$DATA/akaunting.env" ] || cp /var/www/html/.env.icestore-default "$DATA/akaunting.env"
chown www-data:www-data "$DATA/akaunting.env"
ln -sf "$DATA/akaunting.env" /var/www/html/.env
export DB_HOST=127.0.0.1
export DB_PORT=3306
export DB_NAME=akaunting
export DB_USERNAME=akaunting
export DB_PASSWORD
export DB_PREFIX=${DB_PREFIX:-ak_}
export COMPANY_NAME=${COMPANY_NAME:-My Company}
export COMPANY_EMAIL=${COMPANY_EMAIL:-company@example.com}
export ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
export LOCALE=${LOCALE:-en-GB}
PASSWORD_SET=
if [ -n "${ADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; else ADMIN_PASSWORD=${ADMIN_PASSWORD_MADE:0:20}; fi
export ADMIN_PASSWORD
if grep -q '^APP_INSTALLED=true' "$DATA/akaunting.env"; then
  export AKAUNTING_SETUP=false
else
  export AKAUNTING_SETUP=true AKAUNTING_SETUP_TIMEOUT=300
fi

# ---- every other blank variable: Akaunting's default ----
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
CREATE DATABASE IF NOT EXISTS akaunting CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'akaunting'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'akaunting'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON akaunting.* TO 'akaunting'@'127.0.0.1';
GRANT ALL PRIVILEGES ON akaunting.* TO 'akaunting'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7097")"
cred_add EMAIL "$ADMIN_EMAIL"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$ADMIN_PASSWORD"
fi
cred_note "Akaunting uses these on the first install only; change the password later in Akaunting."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
