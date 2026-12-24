#!/bin/bash
# IceStore start script for TeamPass. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password, made on first start.
#   - first start: the MariaDB data folder, the teampass database and user.
#   - the folders TeamPass keeps in /var/www/html/storage (one bind mount).
#   - the CREDENTIALS box: the database details the web installer asks for.
#
# Then supervisord runs MariaDB and upstream's own entrypoint (svc.sh).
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

# ---- TeamPass settings (read by upstream's entrypoint) ----
export DB_HOST=127.0.0.1 DB_PORT=3306 DB_NAME=teampass DB_USER=teampass DB_PASSWORD
[ -n "${DB_PREFIX:-}" ] || DB_PREFIX=teampass_
export DB_PREFIX
TEAMPASS_URL=${TEAMPASS_URL:-http://[ZIMAOS-IP-ADDRESS]:7570}
TEAMPASS_URL=${TEAMPASS_URL%/}
export TEAMPASS_URL

# ---- every other blank variable: TeamPass's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# The whole storage folder is one bind mount, so make every folder the image
# ships in it (upstream's entrypoint makes and chowns the rest).
for d in backups config files logs onthefly recovery sk upload; do
  mkdir -p "/var/www/html/storage/$d"
done
chown nginx:nginx /var/www/html/storage/logs /var/www/html/storage/onthefly /var/www/html/storage/recovery

# ---- database ----
chown -R mysql:mysql "$DATA/mysql"
mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket \
    --skip-test-db > /dev/null
  setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE IF NOT EXISTS teampass CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'teampass'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'teampass'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON teampass.* TO 'teampass'@'127.0.0.1';
GRANT ALL PRIVILEGES ON teampass.* TO 'teampass'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "$TEAMPASS_URL")"
if [ -f /var/www/html/storage/config/settings.php ]; then
  cred_note "TeamPass is installed. Sign in with the admin account you made in the installer."
else
  cred_add INSTALLER "$(cred_url "$TEAMPASS_URL")/install/install.php"
  cred_add "DB HOST" "127.0.0.1"
  cred_add "DB PORT" "3306"
  cred_add "DB NAME" "teampass"
  cred_add "DB USER" "teampass"
  cred_add "DB PASSWORD" "$DB_PASSWORD"
  cred_add "TABLE PREFIX" "$DB_PREFIX"
  cred_note "Type these into the installer. Then restart the app once."
fi
cred_note "The database password is also in /DATA/AppData/teampass/icestore/secrets.env"

exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
