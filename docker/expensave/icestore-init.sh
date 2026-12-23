#!/bin/bash
# IceStore start script for Expensave. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - /data/mysql: the MariaDB data folder; made with mariadb-install-db on
#     first start, with the expensave database and user.
#
# Then supervisord runs MariaDB, Expensave (upstream's boot.sh, then Apache)
# and the queue worker (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql" /run/mysqld
# The queue waits for this; a restart keeps /run, so clear it.
rm -f /run/expensave-ready
umask 077
touch "$SECRETS"
ensure_secret DATABASE_PASS 24
DATABASE_PASS=$(secret DATABASE_PASS)
export DATABASE_PASS
umask 022

# ---- your settings: blank means Expensave's default ----
for v in LOCALE REGISTRATION_DISABLED MAILER_DSN MAILER_FROM FRONTEND_URL API_URL MCP_ALLOWED_HOSTS; do
  [ -n "${!v:-}" ] || unset "$v"
done
export LOCALE=${LOCALE:-en} REGISTRATION_DISABLED=${REGISTRATION_DISABLED:-no}

chown -R mysql:mysql "$DATA/mysql" /run/mysqld

# ---- MariaDB, first start ----
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket \
    --skip-test-db >/dev/null
fi
# Every start: make sure the database and user exist with the password in
# /data/secrets.env (a short MariaDB on the socket only).
setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
  --socket=/run/mysqld/mysqld.sock --skip-networking --pid-file=/run/mysqld/init.pid &
for _ in $(seq 1 60); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
# Expensave sets the session time zone by name (like UTC), so MariaDB needs
# its time zone tables filled once.
if [ "$(mariadb --socket=/run/mysqld/mysqld.sock -u root -N -e 'SELECT COUNT(*) FROM mysql.time_zone_name')" = 0 ]; then
  log "first start: loading time zones into MariaDB"
  mariadb-tzinfo-to-sql /usr/share/zoneinfo 2>/dev/null | mariadb --socket=/run/mysqld/mysqld.sock -u root mysql
fi
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS expensave CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'expensave'@'127.0.0.1' IDENTIFIED BY '${DATABASE_PASS}';
ALTER USER 'expensave'@'127.0.0.1' IDENTIFIED BY '${DATABASE_PASS}';
GRANT ALL PRIVILEGES ON expensave.* TO 'expensave'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
mariadb-admin --socket=/run/mysqld/mysqld.sock -u root shutdown
wait || true

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
