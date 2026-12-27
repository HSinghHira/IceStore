#!/bin/bash
# IceStore start script for HortusFox. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and the first admin's
#     password, made on first start. APP_ADMIN_PASSWORD set in the app
#     settings wins.
#   - the database settings point HortusFox at the MariaDB inside this
#     container.
#   - Every other blank variable is dropped, so HortusFox uses its default
#     (ZimaOS passes settings left empty as empty strings).
#   - first start: the database and its user.
#
# Then supervisord runs MariaDB and upstream's own start script (svc.sh),
# which runs the migrations and makes the admin while there is none.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD 9
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
umask 022

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

export DB_HOST=127.0.0.1 DB_PORT=3306 DB_DATABASE=hortusfox DB_USERNAME=hortusfox DB_PASSWORD DB_CHARSET=utf8mb4
export APP_ADMIN_EMAIL=${APP_ADMIN_EMAIL:-admin@hortusfox.local}
export APP_ADMIN_PASSWORD=${APP_ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}
export APP_DEBUG=${APP_DEBUG:-false}
export APP_TIMEZONE=${APP_TIMEZONE:-${TZ:-UTC}}

chown -R mysql:mysql "$DATA/mysql"
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket \
    --skip-test-db > /dev/null
  mkdir -p /run/mysqld
  chown mysql:mysql /run/mysqld
  setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --datadir="$DATA/mysql" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE IF NOT EXISTS hortusfox CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'hortusfox'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'hortusfox'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON hortusfox.* TO 'hortusfox'@'127.0.0.1';
GRANT ALL PRIVILEGES ON hortusfox.* TO 'hortusfox'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7622")"
cred_add EMAIL "$APP_ADMIN_EMAIL"
cred_add PASSWORD "$APP_ADMIN_PASSWORD"
cred_note "HortusFox makes this admin on first start only; change the password later in your profile."
cred_note "Also saved in /DATA/AppData/hortusfox/data/secrets.env"

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
