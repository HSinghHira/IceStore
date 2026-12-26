#!/bin/bash
# IceStore start script for Frappe Helpdesk. Runs as root, once per start:
#
#   - /data/secrets.env: the MariaDB root password and the Administrator
#     password, made on first start.
#   - MariaDB in /data/mysql, Redis in /data/redis (one Redis for cache,
#     queue and realtime). The bench sites and logs folders are their own
#     binds (the image declares them as volumes).
#   - what frappe_docker's configurator does on every start:
#     common_site_config.json points at the database, Redis and websocket
#     inside this container, and apps.txt lists the installed apps.
#   - first start: `bench new-site frontend --install-app helpdesk` (several
#     minutes). Later starts: `bench --site frontend migrate`, so an image
#     update brings the database along.
#   - blank variables are dropped, so Helpdesk uses its defaults.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
BENCH=/home/frappe/frappe-bench
SITE=frontend

mkdir -p "$DATA/mysql" "$DATA/redis" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_ROOT_PASSWORD 24
ensure_secret ADMIN_PASSWORD 12
umask 022
DB_ROOT_PASSWORD=$(secret DB_ROOT_PASSWORD)
ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- bench sites and logs ----
# The image declares both as volumes, so the app binds them straight from
# the ZimaOS data folder (sites/ and logs/ next to data/). A new, empty
# sites folder gets the image's own files first.
if [ ! -s "$BENCH/sites/apps.json" ]; then cp -a /opt/helpdesk-sites/. "$BENCH/sites/"; fi
chown -R frappe:root "$BENCH/sites" "$BENCH/logs"
chown -R mysql:mysql "$DATA/mysql" /run/mysqld
chown -R redis:redis "$DATA/redis"

as_frappe() { setpriv --reuid=frappe --regid=0 --clear-groups env HOME=/home/frappe "$@"; }

# ---- MariaDB and Redis, in the background for the setup ----
NEW_DB=
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database server"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
  NEW_DB=1
fi
setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
  --socket=/run/mysqld/mysqld.sock --bind-address=127.0.0.1 --port=3306 --skip-name-resolve \
  --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci \
  --skip-character-set-client-handshake --innodb-snapshot-isolation=OFF >/dev/null 2>&1 &
setpriv --reuid=redis --regid=redis --init-groups redis-server --bind 127.0.0.1 --port 6379 \
  --dir "$DATA/redis" --appendonly yes --save "" --daemonize yes >/dev/null
for _ in $(seq 120); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
if [ -n "$NEW_DB" ]; then
  mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED VIA unix_socket OR mysql_native_password USING PASSWORD('${DB_ROOT_PASSWORD}');
CREATE USER IF NOT EXISTS 'root'@'127.0.0.1' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'127.0.0.1' WITH GRANT OPTION;
FLUSH PRIVILEGES;
SQL
fi

# ---- what frappe_docker's configurator does ----
cd "$BENCH"
ls -1 apps > sites/apps.txt
as_frappe bench set-config -g db_host 127.0.0.1 >/dev/null
as_frappe bench set-config -gp db_port 3306 >/dev/null
as_frappe bench set-config -g redis_cache redis://127.0.0.1:6379 >/dev/null
as_frappe bench set-config -g redis_queue redis://127.0.0.1:6379 >/dev/null
as_frappe bench set-config -g redis_socketio redis://127.0.0.1:6379 >/dev/null
as_frappe bench set-config -gp socketio_port 9000 >/dev/null
as_frappe bench set-config -g webserver_host 127.0.0.1 >/dev/null
as_frappe bench set-config -gp webserver_port 8000 >/dev/null

if [ ! -d "sites/$SITE" ]; then
  log "first start: creating the site with Helpdesk (three to five minutes)"
  as_frappe /usr/local/bin/entrypoint.sh bench new-site "$SITE" --mariadb-user-host-login-scope=127.0.0.1 \
    --db-root-username=root --db-root-password="$DB_ROOT_PASSWORD" --admin-password="$ADMIN_PASSWORD" \
    --install-app helpdesk --set-default >/dev/null
  log "first start: the site is ready"
else
  log "migrating the site (only slow after an update)"
  as_frappe /usr/local/bin/entrypoint.sh bench --site "$SITE" migrate >/dev/null
fi

# Upstream's entrypoint step, once for all services: link the image's
# built assets into sites/.
rm -rf "$BENCH/sites/assets"
as_frappe ln -s "$BENCH/assets" "$BENCH/sites/assets"

redis-cli -h 127.0.0.1 shutdown >/dev/null 2>&1 || true
mariadb-admin --socket=/run/mysqld/mysqld.sock -u root shutdown
wait

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7495/helpdesk"
cred_add USERNAME Administrator
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "Change it after signing in. Agents work at /helpdesk; customers open tickets at /helpdesk/my-tickets."

exec "$@"
