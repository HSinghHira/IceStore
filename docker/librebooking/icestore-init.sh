#!/bin/bash
# IceStore start script for LibreBooking. Runs as root on every start:
#
#   - /data/secrets.env: LB_INSTALL_PASSWORD and the database password,
#     made on the first start. A value set in the app settings wins.
#   - LB_INSTALL_PASSWORD opens the web installer at /Web/install.
#   - /config (config.php and the job schedule) and the upload folders are
#     mounted from the app's data folder.
#   - Every blank variable is dropped, so LibreBooking uses its default.
#   - MariaDB: the data folder on the first start, then on every start the
#     librebooking database and user with the password in /data/secrets.env.
#
# Then supervisord runs MariaDB and LibreBooking (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
ensure_secret LB_INSTALL_PASSWORD 12
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

export LB_DATABASE_NAME=librebooking LB_DATABASE_USER=librebooking
export LB_DATABASE_PASSWORD="$DB_PASSWORD" LB_DATABASE_HOSTSPEC=127.0.0.1
export LB_INSTALL_PASSWORD="${LB_INSTALL_PASSWORD:-$(secret LB_INSTALL_PASSWORD)}"
export LB_DEFAULT_TIMEZONE="${LB_DEFAULT_TIMEZONE:-${TZ:-UTC}}"
export LB_SCRIPT_URL="${LB_SCRIPT_URL:-http://localhost:7755/Web}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p /config /var/log/librebooking /var/www/html/Web/uploads/images /var/www/html/Web/uploads/reservation
[ -f /config/lb-jobs-cron ] || cp /usr/local/share/lb-jobs-cron /config/lb-jobs-cron
chown -R www-data:root /config /var/log/librebooking /var/www/html/Web/uploads/images /var/www/html/Web/uploads/reservation

# ---- MariaDB ----
mkdir -p "$DATA/mysql" /run/mysqld
chown mysql:mysql "$DATA/mysql" /run/mysqld
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --auth-root-authentication-method=socket >/dev/null
fi
mariadbd --user=mysql --datadir="$DATA/mysql" --skip-networking --socket=/run/mysqld/boot.sock >/dev/null 2>&1 &
boot=$!
for _ in $(seq 120); do mariadb-admin --socket=/run/mysqld/boot.sock ping >/dev/null 2>&1 && break; sleep 1; done
mariadb --socket=/run/mysqld/boot.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS \`librebooking\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'librebooking'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'librebooking'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'librebooking'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'librebooking'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`librebooking\`.* TO 'librebooking'@'localhost', 'librebooking'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
mariadb-admin --socket=/run/mysqld/boot.sock shutdown
wait "$boot" || true

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7755/Web/install"
cred_add "INSTALL PASSWORD" "$LB_INSTALL_PASSWORD"
cred_note "Open the install page once, enter the install password and press Run, then register: the first account is the admin."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
