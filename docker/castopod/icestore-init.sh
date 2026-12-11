#!/bin/sh
# IceStore start script for Castopod. Runs as root, once per start:
#
#   - /data/icestore/secrets.env: CP_ANALYTICS_SALT and the database password,
#     made on the first start. A value set in the app settings wins.
#   - Castopod is pointed at the MariaDB inside this container.
#   - CP_BASEURL must be the address people open; while it still holds the
#     [ZIMAOS-IP-ADDRESS] placeholder the app does not start.
#   - An http:// address turns off Castopod's https redirect.
#   - first start: the database and its user.
# Then upstream's entrypoint and s6 run as www-data.
set -eu

ROOT=${ICESTORE_ROOT:-/data}
DATA=$ROOT/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

case "${CP_BASEURL:-}" in
  ""|*"["*)
    log "Set CP_BASEURL in the app settings to the address you open Castopod at,"
    log "like http://192.168.1.20:7256 (your ZimaOS address), then start the app again."
    [ -n "${AIO_DRY_RUN:-}" ] && exit 0
    sleep 60
    exit 1
    ;;
esac
CP_BASEURL=${CP_BASEURL%/}
export CP_BASEURL

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret CP_ANALYTICS_SALT 32
ensure_secret DB_PASSWORD 24
CP_ANALYTICS_SALT=${CP_ANALYTICS_SALT:-$(secret CP_ANALYTICS_SALT)}
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$CP_ANALYTICS_SALT" ] && [ -n "$DB_PASSWORD" ] || { log "could not make the secrets"; exit 1; }
export CP_ANALYTICS_SALT
export CP_DATABASE_HOSTNAME=127.0.0.1 CP_DATABASE_NAME=castopod CP_DATABASE_USERNAME=castopod
export CP_DATABASE_PASSWORD="$DB_PASSWORD"
case "$CP_BASEURL" in
  http://*) export CP_DISABLE_HTTPS=${CP_DISABLE_HTTPS:-1} ;;
esac

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: base=$CP_BASEURL https_off=${CP_DISABLE_HTTPS:-} salt_len=${#CP_ANALYTICS_SALT}"
  exit 0
fi

# ---- folders ----
mkdir -p /data/mysql /run/mysqld
chown www-data:www-data /data /data/mysql /run/mysqld /app/public/media
chown root:root "$DATA" "$SECRETS"

# ---- database, first start ----
if [ ! -d /data/mysql/mysql ]; then
  log "first start: creating the database"
  chown -R www-data:www-data /data/mysql
  mariadb-install-db --no-defaults --user=www-data --datadir=/data/mysql \
    --auth-root-authentication-method=socket --skip-test-db > /dev/null
  setpriv --reuid=www-data --regid=www-data --init-groups mariadbd --no-defaults \
    --datadir=/data/mysql --skip-networking --socket=/run/mysqld/mysqld.sock \
    --pid-file=/run/mysqld/mysqld.pid &
  i=0
  until mariadb-admin --no-defaults --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
    i=$((i + 1)); [ "$i" -le 60 ] || { log "MariaDB did not start"; exit 1; }
    sleep 1
  done
  mariadb --no-defaults --socket=/run/mysqld/mysqld.sock -uroot <<SQL
CREATE DATABASE IF NOT EXISTS castopod CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'castopod'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'castopod'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON castopod.* TO 'castopod'@'127.0.0.1';
GRANT ALL PRIVILEGES ON castopod.* TO 'castopod'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --no-defaults --socket=/run/mysqld/mysqld.sock -uroot shutdown
  wait || true
  log "first start: database ready"
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$CP_BASEURL"
cred_add SETUP "$CP_BASEURL/cp-install"
cred_note "Open the SETUP address once to create the first admin, then sign in at $CP_BASEURL/cp-auth/login."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8080/health" &

# Docker hands the container's stdout/stderr to root; programs that reopen
# /dev/stdout or /dev/stderr after setpriv need them to belong to www-data.
chown www-data "/proc/$$/fd/1" "/proc/$$/fd/2"

exec setpriv --reuid=www-data --regid=www-data --init-groups "$@"
