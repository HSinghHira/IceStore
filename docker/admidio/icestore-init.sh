#!/bin/bash
# IceStore start script for Admidio. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on the first start.
#   - first start: MariaDB's data folder in /data/mysql, the admidio
#     database and user.
#   - ADMIDIO_ROOT_PATH: still holding [ZIMAOS-IP-ADDRESS] means it was not
#     set; localhost is used and the log says what to do.
#   - ADMIDIO_* variables left blank in the app settings are dropped, so
#     upstream's defaults apply.
# Then supervisord runs MariaDB and upstream's startup.sh (config.php from
# the ADMIDIO_DB_* values, postfix, Apache on 8080).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(compgen -e); do
  case $v in ADMIDIO_*) [ -n "${!v}" ] || unset "$v" ;; esac
done

ROOT=${ADMIDIO_ROOT_PATH:-http://[ZIMAOS-IP-ADDRESS]:7611}
case $ROOT in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "ADMIDIO_ROOT_PATH is still $ROOT: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, or links will point at localhost"
    ROOT=${ROOT//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export ADMIDIO_ROOT_PATH=${ROOT%/}

mkdir -p "$DATA/mysql" /run/mysqld
chown mysql:mysql "$DATA/mysql" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022

export ADMIDIO_DB_TYPE=mysql ADMIDIO_DB_HOST=127.0.0.1:3306 ADMIDIO_DB_NAME=admidio \
       ADMIDIO_DB_USER=admidio ADMIDIO_DB_PASSWORD="$DB_PASSWORD"

if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  [ -z "${AIO_DRY_RUN:-}" ] || exit 0
  mariadb-install-db --no-defaults --user=mysql --datadir="$DATA/mysql" \
    --auth-root-authentication-method=socket --skip-test-db > /dev/null
  mariadbd --no-defaults --user=mysql --datadir="$DATA/mysql" --skip-networking \
    --socket=/run/mysqld/mysqld.sock --pid-file=/run/mysqld/mysqld.pid &
  i=0
  until mariadb-admin --no-defaults --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
    i=$((i + 1)); [ "$i" -le 60 ] || { log "MariaDB did not start"; exit 1; }
    sleep 1
  done
  mariadb --no-defaults --socket=/run/mysqld/mysqld.sock -uroot <<SQL
CREATE DATABASE IF NOT EXISTS admidio CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'admidio'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'admidio'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON admidio.* TO 'admidio'@'127.0.0.1';
GRANT ALL PRIVILEGES ON admidio.* TO 'admidio'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --no-defaults --socket=/run/mysqld/mysqld.sock -uroot shutdown
  wait || true
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0

cred_reset
cred_add URL "http://<your ZimaOS IP>:7611"
cred_note "First visit: Admidio's installer asks for your organisation and makes the admin account (the database is already set up)"

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
