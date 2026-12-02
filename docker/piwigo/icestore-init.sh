#!/bin/bash
# IceStore start script for Piwigo. Runs as root, once per start:
#
#   - /icestore/secrets.env: the database password and this install's secrets,
#     made on first start. A secret set in the app settings wins.
#   - the database settings point Piwigo at the MariaDB inside this container.
#   - Every other blank variable is dropped, so Piwigo uses its default.
#   - first start: the database and its user.
#
# Then MariaDB starts in the background and s6-overlay's /init (which must
# be PID 1) runs Piwigo as before.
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


# ---- Piwigo settings ----


# ---- every other blank variable: Piwigo's default ----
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
CREATE DATABASE IF NOT EXISTS piwigo CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'piwigo'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'piwigo'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON piwigo.* TO 'piwigo'@'127.0.0.1';
GRANT ALL PRIVILEGES ON piwigo.* TO 'piwigo'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
  log "first start: database ready"
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7104")"
cred_add "DB HOST" "127.0.0.1"
cred_add "DB USER" "piwigo"
cred_add "DB PASSWORD" "$DB_PASSWORD"
cred_add "DB NAME" "piwigo"
cred_note "Enter these on Piwigo's install page, then make your admin account there."

# ---- MariaDB in the background, on 127.0.0.1 only ----
mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld
setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql"   --bind-address=127.0.0.1 --port=3306 --socket=/run/mysqld/mysqld.sock   --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci &
for _ in $(seq 120); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 || { log "MariaDB did not start"; exit 1; }

# Prints the CREDENTIALS banner once Piwigo answers (docker/_common).
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/ &

exec /init
