#!/bin/bash
# IceStore start script for BookLore. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point BookLore at the MariaDB inside this container.
#   - Every other blank variable is dropped, so BookLore uses its default.
#   - first start: the database and its user.
#
# Then supervisord runs the database and BookLore (svc.sh).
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


# ---- BookLore settings ----
export DATABASE_URL="jdbc:mariadb://127.0.0.1:3306/booklore?connectionTimeZone=UTC&forceConnectionTimeZoneToSession=true"
export DATABASE_USERNAME=booklore
export DATABASE_PASSWORD="$DB_PASSWORD"

# ---- every other blank variable: BookLore's default ----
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
  setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE IF NOT EXISTS booklore CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'booklore'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'booklore'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON booklore.* TO 'booklore'@'127.0.0.1';
GRANT ALL PRIVILEGES ON booklore.* TO 'booklore'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
