#!/bin/bash
# IceStore start script for HumHub. Runs as root on every start:
#
#   - /icestore/secrets.env: the database password,
#     made on the first start. A value set in the app settings wins.
#   - HumHub's own files stay in /data. The database and secrets.env are in
#     /icestore, which HumHub's start script does not touch.
#   - Every blank variable is dropped, so HumHub uses its default.
#   - MariaDB: the data folder on the first start, then on every start the
#     humhub database and user with the password in /icestore/secrets.env.
#
# Then supervisord runs MariaDB and HumHub (svc.sh).
set -euo pipefail

DATA=/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24

DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

export HUMHUB_CONFIG__COMPONENTS__DB__DSN="mysql:host=127.0.0.1;port=3306;dbname=humhub"
export HUMHUB_CONFIG__COMPONENTS__DB__USERNAME=humhub
export HUMHUB_CONFIG__COMPONENTS__DB__PASSWORD="$DB_PASSWORD"
export SERVER_NAME="${SERVER_NAME:-:80}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p /data

# ---- MariaDB ----
mkdir -p "$DATA/mysql" /run/mysqld
chown mysql:mysql "$DATA/mysql" /run/mysqld
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket >/dev/null
fi
mariadbd --user=mysql --datadir="$DATA/mysql" --skip-networking --socket=/run/mysqld/boot.sock >/dev/null 2>&1 &
boot=$!
for _ in $(seq 120); do mariadb-admin --socket=/run/mysqld/boot.sock ping >/dev/null 2>&1 && break; sleep 1; done
mariadb --socket=/run/mysqld/boot.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS \`humhub\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'humhub'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'humhub'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'humhub'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'humhub'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`humhub\`.* TO 'humhub'@'localhost', 'humhub'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
mariadb-admin --socket=/run/mysqld/boot.sock shutdown
wait "$boot" || true

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_note "Open HumHub and finish the setup wizard. The database is already filled in; the account you make there is the admin."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
