#!/bin/bash
# IceStore start script for OpenEMR. Runs as root on every start:
#
#   - /icestore/secrets.env: database passwords and the admin password, made on
#     the first start. OpenEMR's own setup makes its tables and the admin.
#   - an empty sites folder is filled from upstream's copy.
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
ensure_secret DB_ADMIN_PASSWORD 24
ensure_secret ADMIN_PASSWORD 12
ensure_secret DB_PASSWORD 24
[ -n "${DB_ADMIN_PASSWORD:-}" ] || DB_ADMIN_PASSWORD=$(secret DB_ADMIN_PASSWORD)
[ -n "$DB_ADMIN_PASSWORD" ] || { log "could not make DB_ADMIN_PASSWORD"; exit 1; }
export DB_ADMIN_PASSWORD
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
[ -n "$ADMIN_PASSWORD" ] || { log "could not make ADMIN_PASSWORD"; exit 1; }
export ADMIN_PASSWORD
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password (is openssl missing?)"; exit 1; }
export DB_PASSWORD

# ---- app settings ----
export MYSQL_HOST=127.0.0.1 MYSQL_PORT=3306
export MYSQL_ROOT_USER=icestore_admin MYSQL_ROOT_PASS=$(secret DB_ADMIN_PASSWORD)
export MYSQL_USER=openemr MYSQL_PASS="$DB_PASSWORD" MYSQL_DATABASE=openemr
export OE_USER=admin OE_PASS=$(secret ADMIN_PASSWORD)

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

OE=/var/www/localhost/htdocs/openemr
if [ ! -d "$OE/sites/default" ]; then
  log "filling the empty sites folder from upstream's copy"
  cp -a /swarm-pieces/sites/. "$OE/sites/"
fi
chown -R apache:root "$OE/sites"

# ---- MariaDB ----
mkdir -p "$DATA/mysql" /run/mysqld
chown -R mysql:mysql "$DATA/mysql" /run/mysqld
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket --skip-test-db >/dev/null
  setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 60); do
    env -u MYSQL_HOST -u MYSQL_PORT mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  # OpenEMR's own setup makes its database and user with this account.
  # (MYSQL_HOST is set for OpenEMR; the mariadb tools read it too.)
  env -u MYSQL_HOST -u MYSQL_PORT mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE USER IF NOT EXISTS 'icestore_admin'@'127.0.0.1' IDENTIFIED BY '${MYSQL_ROOT_PASS}';
GRANT ALL PRIVILEGES ON *.* TO 'icestore_admin'@'127.0.0.1' WITH GRANT OPTION;
FLUSH PRIVILEGES;
SQL
  env -u MYSQL_HOST -u MYSQL_PORT mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait || true
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7792")"
cred_add "USER" "admin"
cred_add "PASSWORD" "$OE_PASS"
cred_note "Change the password after you sign in."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
