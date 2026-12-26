#!/bin/bash
# IceStore start script for LibreKB. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - MariaDB in /data/mysql with a librekb database and user; uploads and
#     the cache in /data/storage.
#   - config.php (made at build from upstream's example) reads every
#     setting from the environment: the database settings are set here,
#     LIBREKB_SYSTEM_URL comes from PUBLIC_URL (links in emails and the
#     API use it; while it still has [ZIMAOS-IP-ADDRESS], localhost is used
#     and the log says what to do), and the MAIL_* variables come from the
#     app settings.
#
# LibreKB's own /install page then makes the admin account on the first
# visit.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PORT=7493
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
WEB=/var/www/html

mkdir -p "$DATA/mysql" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
umask 022
LIBREKB_DB_PASS=$(secret DB_PASSWORD)
export LIBREKB_DB_PASS LIBREKB_DB_HOST=127.0.0.1 LIBREKB_DB_USER=librekb LIBREKB_DB_NAME=librekb

PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:$PORT}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. Links in emails use it."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export LIBREKB_SYSTEM_URL="${PUBLIC_URL%/}/"

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# Uploads and cache in /data.
if [ ! -L "$WEB/storage" ]; then
  mkdir -p "$DATA/storage"
  [ -n "$(ls -A "$DATA/storage")" ] || cp -a /opt/librekb-storage/. "$DATA/storage/"
  rm -rf "$WEB/storage"
  ln -s "$DATA/storage" "$WEB/storage"
fi
mkdir -p "$DATA/storage/uploads" "$DATA/storage/cache"
chown -R www-data:www-data "$DATA/storage"
chown -R mysql:mysql "$DATA/mysql" /run/mysqld

# ---- MariaDB: database and user ----
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
fi
setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
  --socket=/run/mysqld/mysqld.sock --skip-networking --skip-name-resolve >/dev/null 2>&1 &
for _ in $(seq 120); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS librekb CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'librekb'@'127.0.0.1' IDENTIFIED BY '${LIBREKB_DB_PASS}';
ALTER USER 'librekb'@'127.0.0.1' IDENTIFIED BY '${LIBREKB_DB_PASS}';
GRANT ALL PRIVILEGES ON librekb.* TO 'librekb'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
NEW_KB=
if ! mariadb --socket=/run/mysqld/mysqld.sock -u root -N -e "SHOW TABLES FROM librekb" | grep -q .; then NEW_KB=1; fi
mariadb-admin --socket=/run/mysqld/mysqld.sock -u root shutdown
wait

if [ -n "$NEW_KB" ]; then
  log "LibreKB is not set up yet: open ${PUBLIC_URL%/}/install and make the admin account. Until then anyone who can open the page can."
fi
exec "$@"
