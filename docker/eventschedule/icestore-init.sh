#!/bin/sh
# IceStore start script for Event Schedule. Runs as root, once per start:
#   - /data/secrets.env: the database password, made on the first start.
#     Upstream's entrypoint makes the APP_KEY itself and keeps it in the
#     storage folder (storage/app_key).
#   - first start: creates the MariaDB data folder, database and user.
#   - every start: runs upstream's entrypoint once with MariaDB up for a moment
#     (it writes .env and runs the migrations), stops that MariaDB, then
#     starts supervisord, which runs MariaDB, nginx, php-fpm and the scheduler.
set -eu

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

DB_CONNECTION=mysql DB_HOST=127.0.0.1 DB_PORT=3306 DB_DATABASE=eventschedule DB_USERNAME=eventschedule
[ -n "${APP_URL:-}" ] || APP_URL=http://localhost:8080
export DB_PASSWORD DB_CONNECTION DB_HOST DB_PORT DB_DATABASE DB_USERNAME APP_URL

MYSQLD="setpriv --reuid=mysql --regid=mysql --init-groups /usr/bin/mariadbd --no-defaults --datadir=$DATA/mysql --socket=/run/mysqld/mysqld.sock --bind-address=127.0.0.1 --port=3306 --skip-name-resolve"
NEW=0
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --no-defaults --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket >/dev/null
  NEW=1
fi

log "starting MariaDB for the migrations"
$MYSQLD &
DBPID=$!
i=0
until mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
  i=$((i + 1)); [ "$i" -lt 60 ] || { log "MariaDB did not start"; exit 1; }
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS eventschedule CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'eventschedule'@'127.0.0.1' IDENTIFIED BY '$DB_PASSWORD';
ALTER USER 'eventschedule'@'127.0.0.1' IDENTIFIED BY '$DB_PASSWORD';
GRANT ALL ON eventschedule.* TO 'eventschedule'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

# Upstream's entrypoint: settings (.env, APP_KEY) and, with this command, the
# migrations. It runs the command instead of supervisord, so it returns.
eventschedule-entrypoint php artisan migrate --force --no-interaction
find /var/www/html/storage /var/www/html/bootstrap/cache ! -user www-data -exec chown www-data:www-data {} +

kill "$DBPID"
wait "$DBPID" 2>/dev/null || true

cred_reset
cred_add URL "$APP_URL"
cred_note "Open the app and sign up; the first account is the admin."
[ "$NEW" = 0 ] || log "database ready"
exec "$@"
