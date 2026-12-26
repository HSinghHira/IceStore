#!/bin/bash
# IceStore start script for phpList. Runs as root on every start, then
# hands over to upstream's entrypoint:
#
#   - /data/secrets.env: the database password, PHPLIST_SECRET and the
#     admin password, made on first start. Upstream's entrypoint makes the
#     admin (ADMIN_NAME, default admin) on an empty database only; the
#     password is in the CREDENTIALS box until you change it in phpList.
#   - MariaDB in /data/mysql, kept running by a small loop started here,
#     because upstream's entrypoint waits for the database first.
#   - uploaded images in /data/images; /data/config-extra.php, if you add
#     one, is read after phpList's own settings.
#   - blank variables are dropped, so phpList uses its defaults.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret PHPLIST_SECRET 32
ensure_secret ADMIN_PASSWORD 12
umask 022
export PHPLIST_DATABASE_HOST=127.0.0.1 PHPLIST_DATABASE_PORT=3306 PHPLIST_DATABASE_NAME=phplist \
       PHPLIST_DATABASE_USER=phplist PHPLIST_DATABASE_PASSWORD=$(secret DB_PASSWORD)
export PHPLIST_SECRET=$(secret PHPLIST_SECRET) ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
export ADMIN_NAME=${ADMIN_NAME:-admin} ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
export ORGANISATION_NAME=${ORGANISATION_NAME:-phpList}

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

IMG=/var/www/phpList3/public_html/images
if [ ! -L "$IMG" ]; then
  mkdir -p "$DATA/images"
  [ -n "$(ls -A "$DATA/images")" ] || cp -a /opt/phplist-images/. "$DATA/images/"
  rm -rf "$IMG"
  ln -s "$DATA/images" "$IMG"
fi
chown -R www-data:www-data "$DATA/images"
chown -R mysql:mysql "$DATA/mysql" /run/mysqld

if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
fi
MYSQLD=(mariadbd --no-defaults --user=mysql --datadir="$DATA/mysql" --socket=/run/mysqld/mysqld.sock
        --bind-address=127.0.0.1 --port=3306 --skip-name-resolve
        --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci)
# Restarts MariaDB if it stops; it stops with the container.
( while true; do "${MYSQLD[@]}" >/dev/null 2>&1; sleep 3; done ) &
for _ in $(seq 120); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS phplist CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'phplist'@'127.0.0.1' IDENTIFIED BY '${PHPLIST_DATABASE_PASSWORD}';
ALTER USER 'phplist'@'127.0.0.1' IDENTIFIED BY '${PHPLIST_DATABASE_PASSWORD}';
GRANT ALL PRIVILEGES ON phplist.* TO 'phplist'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7497/lists/admin/"
cred_add USERNAME "$ADMIN_NAME"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This is the first admin's password, made for your install. Change it in phpList under Config, Manage administrators."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1/lists/admin/ &

exec "$@"
