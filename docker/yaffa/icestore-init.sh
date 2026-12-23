#!/bin/bash
# IceStore start script for YAFFA. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - /data/mysql: the MariaDB data folder; made with mariadb-install-db on
#     first start, with the yaffa database and user.
#   - /data/storage: YAFFA's storage folder (logs, its APP_KEY), started
#     from the image's own on first start.
#
# Then supervisord runs MariaDB, Redis, YAFFA (upstream's entrypoint:
# migrations, then Apache) and the scheduler (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql" "$DATA/redis" /run/mysqld
if [ ! -d "$DATA/storage" ]; then
  cp -a /var/www/storage.dist "$DATA/storage"
fi
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD
umask 022

# ---- your settings: blank means YAFFA's default ----
for v in APP_URL APP_LOCALE ADMIN_EMAIL REGISTERED_USER_LIMIT EMAIL_VERIFICATION_REQUIRED \
         MAIL_MAILER MAIL_HOST MAIL_PORT MAIL_USERNAME MAIL_PASSWORD MAIL_SCHEME \
         MAIL_FROM_ADDRESS MAIL_FROM_NAME LOG_LEVEL; do
  [ -n "${!v:-}" ] || unset "$v"
done
export APP_TIMEZONE=${APP_TIMEZONE:-${TZ:-UTC}}
# YAFFA's pages call its own API with the sign-in cookie, which Laravel
# Sanctum only accepts from the addresses in SANCTUM_STATEFUL_DOMAINS
# (default: localhost and APP_URL). ZimaOS apps open by IP, so accept the
# address the page was opened on; the CSRF check still applies.
export SANCTUM_STATEFUL_DOMAINS=${SANCTUM_STATEFUL_DOMAINS:-*}

chown -R mysql:mysql "$DATA/mysql" /run/mysqld
chown -R redis:redis "$DATA/redis"

# ---- MariaDB, first start ----
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket \
    --skip-test-db >/dev/null
fi
# Every start: make sure the database and user exist with the password in
# /data/secrets.env (a short MariaDB on the socket only).
setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
  --socket=/run/mysqld/mysqld.sock --skip-networking --pid-file=/run/mysqld/init.pid >/dev/null 2>&1 &
for _ in $(seq 1 60); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS yaffa CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'yaffa'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'yaffa'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON yaffa.* TO 'yaffa'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
mariadb-admin --socket=/run/mysqld/mysqld.sock -u root shutdown
wait || true

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
