#!/bin/bash
# Uploady start script for IceStore. Runs as root on every start:
#   - /data/state/secrets.env keeps the database password (made once).
#   - First start: a new MariaDB in /data/mariadb with the uploady database.
#   - /data/uploads (uploaded files, logo, custom code) is filled from the
#     image once and linked into place. (Upstream's environment.php finds an
#     existing install in the database by itself after an update.)
#   - Then upstream's entrypoint and s6 start MariaDB, php-fpm and Apache.
set -eu
DATA=/data
STATE=$DATA/state
SECRETS=$STATE/secrets.env
WEB=/var/www/html
. /usr/local/lib/icestore/lib.sh
export LOG_TAG=icestore

mkdir -p "$STATE" "$DATA/mariadb" "$DATA/uploads" /run/mysqld
(umask 077; touch "$SECRETS")
ensure_secret DB_PASSWORD 16
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }

if [ -z "$(ls -A "$DATA/uploads" 2>/dev/null)" ]; then cp -a /opt/uploady/uploads/. "$DATA/uploads/"; fi
if [ ! -L "$WEB/uploads" ]; then rm -rf "${WEB:?}/uploads"; ln -s "$DATA/uploads" "$WEB/uploads"; fi
chown -R www-data:www-data "$DATA/uploads"

chown -R mysql:mysql "$DATA/mariadb" /run/mysqld
if [ ! -d "$DATA/mariadb/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mariadb" --auth-root-authentication-method=socket >/dev/null
  setpriv --reuid=mysql --regid=mysql --init-groups /usr/sbin/mariadbd --datadir="$DATA/mariadb" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 1 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE uploady CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'uploady'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL ON uploady.* TO 'uploady'@'127.0.0.1';
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait
fi

export UPLOADY_DB_HOST=127.0.0.1 UPLOADY_DB_USER=uploady UPLOADY_DB_NAME=uploady
export UPLOADY_DB_PASS="$DB_PASSWORD"
# Blank or "auto": config.php follows the browser's address.
export UPLOADY_SITE_URL=${UPLOADY_SITE_URL:-auto}
for v in UPLOADY_MAX_SIZE UPLOADY_UPLOAD_FOLDER UPLOADY_HASH_FILENAMES UPLOADY_CLAMAV_SOCKET; do
  [ -n "${!v:-}" ] || unset "$v"
done

cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7481")"
if [ ! -d "$DATA/mariadb/uploady" ] || [ -z "$(ls "$DATA/mariadb/uploady" | grep -v db.opt)" ]; then
  cred_note "Open http://[ZIMAOS-IP-ADDRESS]:7481/install.php to make the database tables and your admin account."
fi
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &

exec docker-php-serversideup-entrypoint "$@"
