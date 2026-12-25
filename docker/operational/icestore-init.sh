#!/bin/bash
# IceStore start script for Operational. Runs as root on every start:
#
#   - /icestore/secrets.env: the database password and SECRET; /icestore/vapid.json:
#     the push keys, all made on the first start.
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
ensure_secret SECRET 32
ensure_secret DB_PASSWORD 24
[ -n "${SECRET:-}" ] || SECRET=$(secret SECRET)
[ -n "$SECRET" ] || { log "could not make SECRET"; exit 1; }
export SECRET
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
if [ ! -s "$DATA/vapid.json" ]; then
  (cd /monorepo && node -e 'process.stdout.write(JSON.stringify(require("web-push").generateVAPIDKeys()))') > "$DATA/vapid.json"
fi
VAPID_PUBLIC_KEY=$(node -e 'process.stdout.write(require(process.argv[1]).publicKey)' "$DATA/vapid.json")
VAPID_PRIVATE_KEY=$(node -e 'process.stdout.write(require(process.argv[1]).privateKey)' "$DATA/vapid.json")
APP_URL=${APP_URL:-http://localhost:7823}
export VAPID_PUBLIC_KEY VAPID_PRIVATE_KEY APP_URL
export VAPID_EMAIL=${VAPID_EMAIL:-mailto:admin@localhost}
export VITE_API_URL=/api VITE_PUSH_SERVER_KEY=$VAPID_PUBLIC_KEY
export API_URL=${APP_URL%/}/api CORS=${CORS:-*} NODE_ENV=production PORT=2000
export DATABASE_URL="mysql://operational:${DB_PASSWORD}@127.0.0.1:3306/operational"
cp /var/www/html/index.html.orig /var/www/html/index.html
mkdir -p "$DATA/uploads"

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
CREATE DATABASE IF NOT EXISTS operational CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'operational'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'operational'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON operational.* TO 'operational'@'127.0.0.1';
GRANT ALL PRIVILEGES ON operational.* TO 'operational'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7823")"
cred_note "Make your account on the first visit."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
