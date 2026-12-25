#!/bin/bash
# IceStore start script for Mixpost. Runs as root on every start:
#
#   - /icestore/secrets.env: the database password; /icestore/app_key: APP_KEY,
#     both made on the first start.
#   - upstream's start.sh then migrates the database; the first account is made
#     on the web page.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
if [ ! -s "$DATA/app_key" ]; then
  printf 'base64:%s\n' "$(openssl rand -base64 32)" > "$DATA/app_key"
  chmod 600 "$DATA/app_key"
fi
APP_KEY=$(cat "$DATA/app_key")
export APP_KEY APP_URL=${APP_URL:-http://localhost:7821}
export DB_HOST=127.0.0.1 DB_PORT=3306 DB_DATABASE=mixpost DB_USERNAME=mixpost
export REDIS_HOST=127.0.0.1 REDIS_PORT=6379
mkdir -p "$DATA/redis"
chown redis:redis "$DATA/redis"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- MariaDB ----
mkdir -p "$DATA/mysql" /run/mysqld
chown -R mysql:mysql "$DATA/mysql" /run/mysqld
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket --skip-test-db >/dev/null
  setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE IF NOT EXISTS mixpost CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'mixpost'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'mixpost'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON mixpost.* TO 'mixpost'@'127.0.0.1';
GRANT ALL PRIVILEGES ON mixpost.* TO 'mixpost'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7821")"
cred_note "Make your account on the first visit; the first account is the admin."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
