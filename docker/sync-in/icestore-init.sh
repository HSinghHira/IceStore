#!/bin/bash
# IceStore start script for Sync-in. Runs as root on every start:
#
#   - /icestore/secrets.env: database password, token secrets, MFA key and
#     admin password, made on the first start.
#   - the first start makes the admin account with that password.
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
ensure_secret ACCESS_SECRET 48
ensure_secret REFRESH_SECRET 48
ensure_secret ENCRYPTION_KEY 48
ensure_secret ADMIN_PASSWORD 12
ensure_secret DB_PASSWORD 24
[ -n "${ACCESS_SECRET:-}" ] || ACCESS_SECRET=$(secret ACCESS_SECRET)
[ -n "$ACCESS_SECRET" ] || { log "could not make ACCESS_SECRET"; exit 1; }
export ACCESS_SECRET
[ -n "${REFRESH_SECRET:-}" ] || REFRESH_SECRET=$(secret REFRESH_SECRET)
[ -n "$REFRESH_SECRET" ] || { log "could not make REFRESH_SECRET"; exit 1; }
export REFRESH_SECRET
[ -n "${ENCRYPTION_KEY:-}" ] || ENCRYPTION_KEY=$(secret ENCRYPTION_KEY)
[ -n "$ENCRYPTION_KEY" ] || { log "could not make ENCRYPTION_KEY"; exit 1; }
export ENCRYPTION_KEY
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
[ -n "$ADMIN_PASSWORD" ] || { log "could not make ADMIN_PASSWORD"; exit 1; }
export ADMIN_PASSWORD
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
export SYNCIN_MYSQL_URL="mysql://sync_in:${DB_PASSWORD}@127.0.0.1:3306/sync_in"
export SYNCIN_AUTH_TOKEN_ACCESS_SECRET=$(secret ACCESS_SECRET) SYNCIN_AUTH_TOKEN_REFRESH_SECRET=$(secret REFRESH_SECRET)
export SYNCIN_AUTH_ENCRYPTIONKEY=$(secret ENCRYPTION_KEY)
export INIT_ADMIN=1 INIT_ADMIN_LOGIN=admin INIT_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
export PUID=${PUID:-1000} PGID=${PGID:-1000}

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
CREATE DATABASE IF NOT EXISTS sync_in CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'sync_in'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'sync_in'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON sync_in.* TO 'sync_in'@'127.0.0.1';
GRANT ALL PRIVILEGES ON sync_in.* TO 'sync_in'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7786")"
cred_add "USER" "admin"
cred_add "PASSWORD" "$INIT_ADMIN_PASSWORD"
cred_note "Change the password after you sign in."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
