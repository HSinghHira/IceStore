#!/bin/bash
# IceStore start script for RomM. Runs as root, once per start:
#
#   - /romm/icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point RomM at the MariaDB inside this container.
#   - Every other blank variable is dropped, so RomM uses its default.
#   - first start: the database and its user.
#
# Then MariaDB starts in the background and upstream's entrypoint hands
# over to s6-overlay's /init, which must be PID 1 (so no supervisord here).
set -euo pipefail

DATA=/romm/icestore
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
ensure_secret ROMM_AUTH_SECRET_KEY 32
[ -n "${ROMM_AUTH_SECRET_KEY:-}" ] || ROMM_AUTH_SECRET_KEY=$(secret ROMM_AUTH_SECRET_KEY)
export ROMM_AUTH_SECRET_KEY


# ---- RomM settings ----
export DB_HOST=127.0.0.1
export DB_PORT=3306
export DB_NAME=romm
export DB_USER=romm
export DB_PASSWD="$DB_PASSWORD"

# ---- every other blank variable: RomM's default ----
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
CREATE DATABASE IF NOT EXISTS romm CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'romm'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'romm'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON romm.* TO 'romm'@'127.0.0.1';
GRANT ALL PRIVILEGES ON romm.* TO 'romm'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

# ---- MariaDB in the background, on 127.0.0.1 only ----
mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld
setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql"   --bind-address=127.0.0.1 --port=3306 --socket=/run/mysqld/mysqld.sock   --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci &
for _ in $(seq 120); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 || { log "MariaDB did not start"; exit 1; }

cd /romm
exec /docker-entrypoint.sh /init
