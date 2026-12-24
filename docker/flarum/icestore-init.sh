#!/bin/bash
# IceStore start script for Flarum. Runs as root on every start:
#
#   - /icestore/secrets.env: the database password, made on the first start.
#   - first start: mariadb-install-db, the flarum database and user.
#   - FLARUM_BASE_URL with [ZIMAOS-IP-ADDRESS] still in it: localhost is used
#     and the log says what to set.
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
[ -n "${DB_PASSWORD:-}" ] || DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make DB_PASSWORD"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
export DB_HOST=127.0.0.1 DB_PORT=3306 DB_NAME=flarum DB_USER=flarum DB_TIMEOUT=${DB_TIMEOUT:-180}
FLARUM_BASE_URL=${FLARUM_BASE_URL:-http://[ZIMAOS-IP-ADDRESS]:7784}
case $FLARUM_BASE_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "FLARUM_BASE_URL is still $FLARUM_BASE_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7784. Until then Flarum only works at http://localhost:7784."
    FLARUM_BASE_URL=${FLARUM_BASE_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export FLARUM_BASE_URL

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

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
CREATE DATABASE IF NOT EXISTS flarum CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'flarum'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'flarum'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON flarum.* TO 'flarum'@'127.0.0.1';
GRANT ALL PRIVILEGES ON flarum.* TO 'flarum'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7784")"
cred_add "ADDRESS" "$FLARUM_BASE_URL"
cred_add "USER" "flarum"
cred_add "PASSWORD" "flarum"
cred_note "This is Flarum's first admin login. Change the password straight away."

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8000/ &
# Hosts without IPv6: nginx stops on its "listen [::]:8000" line, so drop it.
if [ ! -e /proc/net/if_inet6 ]; then
  sed -i '/listen \[::\]/d' /tpls/etc/nginx/nginx.conf 2>/dev/null || true
fi

exec /init
