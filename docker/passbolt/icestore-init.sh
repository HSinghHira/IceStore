#!/bin/bash
# IceStore start script for Passbolt. Runs as root, once per start:
#   - /data/secrets.env: the database password, made on the first start.
#     Upstream's entrypoint makes the server GPG key (/etc/passbolt/gpg) and
#     the JWT keys (/etc/passbolt/jwt) itself; keep those folders.
#   - first start: creates the MariaDB data folder, database and user.
#   - starts MariaDB for upstream's install/migrate step. The supervisord shim
#     stops it again before the real supervisord starts its own.
# Then upstream's /docker-entrypoint.sh.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
umask 022
chown -R mysql:mysql "$DATA/mysql" /run/mysqld

DATASOURCES_DEFAULT_HOST=127.0.0.1
DATASOURCES_DEFAULT_PORT=3306
DATASOURCES_DEFAULT_USERNAME=passbolt
DATASOURCES_DEFAULT_PASSWORD=$DB_PASSWORD
DATASOURCES_DEFAULT_DATABASE=passbolt
[ -n "${APP_FULL_BASE_URL:-}" ] || APP_FULL_BASE_URL=http://localhost
[ -n "${PASSBOLT_SSL_FORCE:-}" ] || case "$APP_FULL_BASE_URL" in https://*) PASSBOLT_SSL_FORCE=true ;; *) PASSBOLT_SSL_FORCE=false ;; esac
export DATASOURCES_DEFAULT_HOST DATASOURCES_DEFAULT_PORT DATASOURCES_DEFAULT_USERNAME DATASOURCES_DEFAULT_PASSWORD DATASOURCES_DEFAULT_DATABASE APP_FULL_BASE_URL PASSBOLT_SSL_FORCE

# Every other blank variable: Passbolt's default.
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --no-defaults --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket >/dev/null
fi

log "starting MariaDB for the install step"
/usr/sbin/mariadbd --no-defaults --user=mysql --datadir="$DATA/mysql" --socket=/run/mysqld/mysqld.sock \
  --bind-address=127.0.0.1 --port=3306 --skip-name-resolve --pid-file=/run/mysqld/icestore-temp.pid &
i=0
until mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
  i=$((i + 1)); [ "$i" -lt 60 ] || { log "MariaDB did not start"; exit 1; }
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS passbolt CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'passbolt'@'127.0.0.1' IDENTIFIED BY '$DB_PASSWORD';
ALTER USER 'passbolt'@'127.0.0.1' IDENTIFIED BY '$DB_PASSWORD';
GRANT ALL ON passbolt.* TO 'passbolt'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

exec "$@"
