#!/bin/bash
# FOSSBilling start script for IceStore.
#   - /data/state/secrets.env keeps the database password (made once).
#   - First start: a new MariaDB in /data/mariadb with the fossbilling
#     database and user.
#   - /data/data is FOSSBilling's data folder (filled from the image once);
#     /data/config.php is the config the installer writes (copied back into
#     place on every start, and saved there by fossbilling-keep-config).
#   - Then supervisord starts MariaDB, cron and Apache.
set -eu
DATA=/data
STATE=$DATA/state
SECRETS=$STATE/secrets.env
WEB=/var/www/html
. /usr/local/lib/icestore/lib.sh
export LOG_TAG=icestore

mkdir -p "$STATE" "$DATA/mariadb" /run/mysqld
(umask 077; touch "$SECRETS")
ensure_secret DB_PASSWORD 16
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] || { log "could not make the database password"; exit 1; }

# data folder
mkdir -p "$DATA/data"
if [ -z "$(ls -A "$DATA/data" 2>/dev/null)" ]; then cp -a /opt/fossbilling-data/. "$DATA/data/"; fi
if [ ! -L "$WEB/data" ]; then rm -rf "${WEB:?}/data"; ln -s "$DATA/data" "$WEB/data"; fi
chown -R www-data:www-data "$DATA/data"

# config.php (after installing)
if [ -s "$DATA/config.php" ]; then
  cp -f "$DATA/config.php" "$WEB/config.php"
  chown www-data:www-data "$WEB/config.php"
  rm -rf "${WEB:?}/install"
fi

chown -R mysql:mysql "$DATA/mariadb" /run/mysqld
if [ ! -d "$DATA/mariadb/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mariadb" --auth-root-authentication-method=socket >/dev/null
  setpriv --reuid=mysql --regid=mysql --init-groups /usr/sbin/mariadbd --datadir="$DATA/mariadb" \
    --skip-networking --socket=/run/mysqld/mysqld.sock &
  for _ in $(seq 1 60); do
    mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
    sleep 1
  done
  mariadb --socket=/run/mysqld/mysqld.sock <<SQL
CREATE DATABASE fossbilling CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'fossbilling'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL ON fossbilling.* TO 'fossbilling'@'127.0.0.1';
SQL
  mariadb-admin --socket=/run/mysqld/mysqld.sock shutdown
  wait
fi

# The installer page reads this to fill in its database fields.
export ICESTORE_DB_PASSWORD="$DB_PASSWORD"

cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7479")"
if [ ! -s "$DATA/config.php" ]; then
  cred_add "Database host" "127.0.0.1"
  cred_add "Database name" "fossbilling"
  cred_add "Database user" "fossbilling"
  cred_add "Database password" "$DB_PASSWORD"
  cred_note "Open the address above to run the installer. The database fields are filled in; you choose the admin email and password."
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/fossbilling.conf
