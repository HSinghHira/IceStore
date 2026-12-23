#!/bin/bash
# IceStore start script for Wavelog. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on the first start.
#   - PUID/PGID always set, so upstream's entrypoint makes the data
#     folders writable for Apache.
#   - first start: MariaDB's data folder, the wavelog database and user.
#   - the CREDENTIALS box in the log shows the database details to type
#     into Wavelog's web installer on the first visit.
#
# Then supervisord runs MariaDB and Wavelog (Apache, cron).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mysql" /run/mysqld
chown mysql:mysql "$DATA/mysql" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }
umask 022
# Upstream's entrypoint only fixes folder ownership when PUID/PGID are set;
# the folders ZimaOS makes are root-owned, so always set them (33 is
# www-data, upstream's default).
export PUID=${PUID:-33} PGID=${PGID:-33}

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --no-defaults --user=mysql --datadir="$DATA/mysql" \
    --auth-root-authentication-method=socket --skip-test-db > /dev/null
  mariadbd --no-defaults --user=mysql --datadir="$DATA/mysql" --skip-networking \
    --socket=/run/mysqld/mysqld.sock --pid-file=/run/mysqld/mysqld.pid &
  i=0
  until mariadb-admin --no-defaults --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1; do
    i=$((i + 1)); [ "$i" -le 60 ] || { log "MariaDB did not start"; exit 1; }
    sleep 1
  done
  mariadb --no-defaults --socket=/run/mysqld/mysqld.sock -uroot <<SQL
CREATE DATABASE IF NOT EXISTS wavelog CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS 'wavelog'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'wavelog'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON wavelog.* TO 'wavelog'@'127.0.0.1';
GRANT ALL PRIVILEGES ON wavelog.* TO 'wavelog'@'localhost';
FLUSH PRIVILEGES;
SQL
  mariadb-admin --no-defaults --socket=/run/mysqld/mysqld.sock -uroot shutdown
  wait || true
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7951"
if [ -f /var/www/html/application/config/docker/database.php ]; then
  cred_note "Wavelog is set up. Sign in with the user you made in the installer."
else
  cred_note "First visit: Wavelog's installer asks for the database. Type:"
  cred_add "DB HOST" "127.0.0.1"
  cred_add "DB NAME" "wavelog"
  cred_add "DB USER" "wavelog"
  cred_add "DB PASSWORD" "$DB_PASSWORD"
fi
/usr/local/lib/icestore/credentials.sh http://127.0.0.1/ &

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
