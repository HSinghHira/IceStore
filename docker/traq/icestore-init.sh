#!/bin/bash
# IceStore start script for traQ. Runs as root, once per start:
#
#   - /data/secrets.env: the MariaDB password and ADMIN_PASSWORD, the
#     password of traQ's first user "traq" (upstream starts it with the
#     password "traq"; svc.sh changes it to this one), made on the first start.
#   - /data/mysql: MariaDB; /data/storage: uploaded files and icons.
#   - traQ reads its settings from TRAQ_* variables (TRAQ_ORIGIN,
#     TRAQ_ALLOWSIGNUP, ...); the database and storage ones are set here.
#
# Then supervisord runs MariaDB, traQ and Caddy (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql" "$DATA/storage" "$DATA/caddy" /run/mysqld
umask 077
touch "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD 9
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD="Ice-$(secret ADMIN_PASSWORD)"
umask 022

export TRAQ_MARIADB_HOST=127.0.0.1 TRAQ_MARIADB_PORT=3306 TRAQ_MARIADB_USERNAME=traq \
       TRAQ_MARIADB_PASSWORD="$DB_PASSWORD" TRAQ_MARIADB_DATABASE=traq \
       TRAQ_STORAGE_TYPE=local TRAQ_STORAGE_LOCAL_DIR=/data/storage TRAQ_PORT=3000 \
       ADMIN_PASSWORD
[ -n "${TRAQ_ORIGIN:-}" ] || unset TRAQ_ORIGIN

# Every other blank variable: traQ's default.
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

chown -R mysql:mysql "$DATA/mysql" /run/mysqld
chown -R traq:traq "$DATA/storage"
chown -R root:root "$DATA/caddy"

# ---- MariaDB ----
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
fi
# Start it once on the socket to make the user, database and password match.
mariadbd --no-defaults --user=mysql --datadir="$DATA/mysql" --skip-networking \
  --socket=/run/mysqld/mysqld.sock >/tmp/mariadb-init.log 2>&1 &
mpid=$!
for _ in $(seq 1 60); do mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break; sleep 1; done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS traq CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS 'traq'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'traq'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON traq.* TO 'traq'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
mariadb-admin --socket=/run/mysqld/mysqld.sock -u root shutdown
wait "$mpid" 2>/dev/null || true

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:8502"
cred_add USER "traq"
cred_add PASSWORD "${ADMIN_PASSWORD}"
cred_note "traq is the admin account. The password is saved in /DATA/AppData/traq/data/secrets.env (with Ice- in front). Add more people under Settings, or set TRAQ_ALLOWSIGNUP=true to let them sign up."

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
