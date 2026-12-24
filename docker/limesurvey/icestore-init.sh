#!/bin/bash
# IceStore start script for LimeSurvey. Runs as root on every start:
#
#   - /data/secrets.env: ADMIN_PASSWORD and the database password,
#     made on the first start. A value set in the app settings wins.
#   - ADMIN_PASSWORD is the first admin's password, used when the survey
#     tables are made on the first start.
#   - Uploads and security.php (the encryption keys) are kept in /data.
#   - Every blank variable is dropped, so LimeSurvey uses its default.
#   - MariaDB: the data folder on the first start, then on every start the
#     limesurvey database and user with the password in /data/secrets.env.
#
# Then supervisord runs MariaDB and LimeSurvey (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD 12
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD

export DB_TYPE=mysql DB_HOST=127.0.0.1 DB_PORT=3306 DB_NAME=limesurvey DB_USERNAME=limesurvey
export ADMIN_USER="${ADMIN_USER:-admin}"
export ADMIN_PASSWORD="${ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}"
export LISTEN_PORT=8080

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

mkdir -p /data/upload /data/config
if [ ! -e /data/upload/.icestore ]; then
  cp -a /var/www/html/upload/. /data/upload/ 2>/dev/null || true
  touch /data/upload/.icestore
fi
if [ ! -L /var/www/html/upload ]; then
  rm -rf /var/www/html/upload
  ln -s /data/upload /var/www/html/upload
fi
ln -sfn /data/config/security.php /var/www/html/application/config/security.php
chown -R www-data:www-data /data/upload /data/config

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
CREATE DATABASE IF NOT EXISTS \`limesurvey\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'limesurvey'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'limesurvey'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'limesurvey'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'limesurvey'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`limesurvey\`.* TO 'limesurvey'@'localhost', 'limesurvey'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
mariadb-admin --socket=/run/mysqld/boot.sock shutdown
wait "$boot" || true

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7756/admin"
cred_add USERNAME "$ADMIN_USER"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This is the first password. If you change it in LimeSurvey, this box still shows the old one."

exec /usr/bin/supervisord -n -c /etc/icestore-supervisord.conf
