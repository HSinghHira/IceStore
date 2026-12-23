#!/bin/bash
# IceStore start script for PriceBuddy.
#   - /data/secrets.env keeps the app key, the database password and the
#     first admin password, made once.
#   - storage lives in /data/storage (copied from the image on first start).
#   - MariaDB runs with its files in /data/mysql; then upstream's start
#     script migrates, makes the admin user (APP_USER_EMAIL) and runs Apache,
#     cron and the queue worker. If MariaDB or the app stops, the container
#     stops.
set -eu

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql" /run/mysqld
touch "$SECRETS"; chmod 600 "$SECRETS"
ensure_b64 APP_KEY 32
ensure_secret DB_PASS 24
ensure_secret ADMIN_PASSWORD 12

if [ ! -d "$DATA/storage" ]; then
  cp -a /opt/pricebuddy-storage.dist "$DATA/storage"
fi
chown -R www-data:www-data "$DATA/storage"
chown -R mysql:mysql "$DATA/mysql" /run/mysqld

export APP_KEY="base64:$(secret APP_KEY)"
export DB_PASSWORD="$(secret DB_PASS)"
ADMIN_PW=$(secret ADMIN_PASSWORD)
export APP_USER_PASSWORD="$ADMIN_PW"
export APP_USER_EMAIL="${APP_USER_EMAIL:-admin@example.com}"

# Leave settings that were added blank to PriceBuddy's own defaults.
for v in APP_URL SCRAPER_BASE_URL AFFILIATE_ENABLED DEFAULT_STORES_COUNTRY APP_USER_NAME; do
  [ -z "${!v:-}" ] && unset "$v"
done

NEW=0
if [ ! -d "$DATA/mysql/mysql" ]; then
  NEW=1
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
fi

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run: database folder and secrets ready, stopping"
  exit 0
fi

mariadbd --user=mysql --datadir="$DATA/mysql" --socket=/run/mysqld/mysqld.sock \
  --bind-address=127.0.0.1 --port=3306 --skip-name-resolve --skip-log-bin &
DBPID=$!

i=0
until mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
  i=$((i+1)); [ $i -gt 60 ] && { log "MariaDB did not start"; exit 1; }
  sleep 1
done

# Runs every start, so a lost grant or a changed password is put right.
mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE IF NOT EXISTS pricebuddy CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'pricebuddy'@'127.0.0.1' IDENTIFIED BY '$DB_PASSWORD';
CREATE USER IF NOT EXISTS 'pricebuddy'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
ALTER USER 'pricebuddy'@'127.0.0.1' IDENTIFIED BY '$DB_PASSWORD';
ALTER USER 'pricebuddy'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
GRANT ALL ON pricebuddy.* TO 'pricebuddy'@'127.0.0.1';
GRANT ALL ON pricebuddy.* TO 'pricebuddy'@'localhost';
FLUSH PRIVILEGES;
SQL

cred_reset
cred_add URL "http://<your ZimaOS IP>:7445"
cred_add EMAIL "$APP_USER_EMAIL"
cred_add PASSWORD "$ADMIN_PW"
cred_note "This is the first account's password. Change it under your profile after you sign in."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1/ &

cd /app
"$@" &
APPPID=$!
trap 'kill $APPPID 2>/dev/null; mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown 2>/dev/null; exit 0' TERM INT

while kill -0 $APPPID 2>/dev/null && kill -0 $DBPID 2>/dev/null; do sleep 2; done
log "a process stopped, stopping the container"
kill $APPPID 2>/dev/null || true
mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown 2>/dev/null || true
exit 1
