#!/bin/bash
# IceStore start script for ProjectSend.
#   - /data/secrets.env keeps the database password and the first admin
#     password, made once. Upstream makes and keeps APP_KEY itself, in the
#     storage volume.
#   - MariaDB runs with its files in /data/mysql (not in storage, which
#     upstream chowns to www-data on every start). Then upstream's
#     entrypoint migrates, creates the admin (ADMIN_EMAIL) if there is none
#     yet and starts supervisord. If MariaDB or the app stops, the container
#     stops.
set -eu

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql" /run/mysqld
touch "$SECRETS"; chmod 600 "$SECRETS"
ensure_secret DB_PASS 24
ensure_secret ADMIN_PASSWORD 12
chown -R mysql:mysql "$DATA/mysql" /run/mysqld

export DB_PASSWORD="$(secret DB_PASS)"
ADMIN_PW=$(secret ADMIN_PASSWORD)
export ADMIN_PASSWORD="$ADMIN_PW"
export ADMIN_EMAIL="${ADMIN_EMAIL:-admin@example.com}"

# Leave settings that were added blank to ProjectSend's own defaults.
for v in APP_URL ADMIN_NAME TRUSTED_PROXIES MAIL_MAILER MAIL_HOST MAIL_PORT MAIL_USERNAME MAIL_PASSWORD MAIL_FROM_ADDRESS MAIL_FROM_NAME; do
  [ -z "${!v:-}" ] && unset "$v"
done

if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
fi

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run: database folder and secrets ready, stopping"
  exit 0
fi

# --no-defaults: Alpine's my.cnf turns on skip-networking.
mariadbd --no-defaults --user=mysql --datadir="$DATA/mysql" --socket=/run/mysqld/mysqld.sock \
  --bind-address=127.0.0.1 --port=3306 --skip-name-resolve --skip-log-bin \
  --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci &
DBPID=$!

i=0
until mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
  i=$((i+1)); [ $i -gt 60 ] && { log "MariaDB did not start"; exit 1; }
  sleep 1
done

# Runs every start, so a lost grant or a changed password is put right.
mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE IF NOT EXISTS projectsend CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'projectsend'@'127.0.0.1' IDENTIFIED BY '$DB_PASSWORD';
CREATE USER IF NOT EXISTS 'projectsend'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
ALTER USER 'projectsend'@'127.0.0.1' IDENTIFIED BY '$DB_PASSWORD';
ALTER USER 'projectsend'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
GRANT ALL ON projectsend.* TO 'projectsend'@'127.0.0.1';
GRANT ALL ON projectsend.* TO 'projectsend'@'localhost';
FLUSH PRIVILEGES;
SQL

cred_reset
cred_add URL "http://<your ZimaOS IP>:7446"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PW"
cred_note "This is the first administrator's password. Change it under My account after you sign in."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1/ &

projectsend-entrypoint "$@" &
APPPID=$!
trap 'kill $APPPID 2>/dev/null; mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown 2>/dev/null; exit 0' TERM INT

while kill -0 $APPPID 2>/dev/null && kill -0 $DBPID 2>/dev/null; do sleep 2; done
log "a process stopped, stopping the container"
kill $APPPID 2>/dev/null || true
mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown 2>/dev/null || true
exit 1
