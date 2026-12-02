#!/bin/bash
# IceStore start script for Leantime. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point Leantime at the MariaDB inside this container.
#   - Every other blank variable is dropped, so Leantime uses its default.
#   - first start: the database and its user.
#
# Then supervisord runs the database and Leantime (svc.sh).
set -euo pipefail

DATA=/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD
ensure_secret LEAN_SESSION_PASSWORD 32
[ -n "${LEAN_SESSION_PASSWORD:-}" ] || LEAN_SESSION_PASSWORD=$(secret LEAN_SESSION_PASSWORD)
export LEAN_SESSION_PASSWORD


# ---- Leantime settings ----
export LEAN_DB_HOST=127.0.0.1
export LEAN_DB_PORT=3306
export LEAN_DB_USER=leantime
export LEAN_DB_PASSWORD="$DB_PASSWORD"
export LEAN_DB_DATABASE=leantime
LEAN_APP_URL=${LEAN_APP_URL:-http://[ZIMAOS-IP-ADDRESS]:7106}
case $LEAN_APP_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "LEAN_APP_URL is still $LEAN_APP_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7106. Until then links Leantime makes point at localhost."
    LEAN_APP_URL=${LEAN_APP_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export LEAN_APP_URL
mkdir -p /var/www/html/userfiles /var/www/html/public/userfiles
chown -R www-data:0 /var/www/html/userfiles /var/www/html/public/userfiles

# ---- every other blank variable: Leantime's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- database ----
chown -R mysql:mysql "$DATA/mysql"
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket \
    --skip-test-db > /dev/null
  mkdir -p /run/mysqld
  chown mysql:mysql /run/mysqld
  setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE IF NOT EXISTS leantime CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'leantime'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'leantime'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON leantime.* TO 'leantime'@'127.0.0.1';
GRANT ALL PRIVILEGES ON leantime.* TO 'leantime'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
