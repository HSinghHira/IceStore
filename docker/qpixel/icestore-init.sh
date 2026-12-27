#!/bin/bash
# IceStore start script for QPixel. Runs as root, once per start:
#
#   - /data/secrets.env: the Rails secret, the database and Redis
#     passwords and the admin's first password, made on first start.
#   - MariaDB in /data/mysql with a qpixel database and user, Redis in
#     /data/redis, uploads in /data/storage.
#   - first start: upstream's schema, tags view and seeds, then one
#     community and the admin account (setup.rb).
#   - every start: migrations and seeds (upstream's own start does both),
#     and the community's address is set from PUBLIC_URL, because QPixel
#     picks the community by the address in the browser.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PORT=7536
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
APP=/opt/qpixel

mkdir -p "$DATA/mysql" "$DATA/redis" "$DATA/storage" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret SECRET_KEY_BASE 64
ensure_secret DB_PASSWORD 16
ensure_secret REDIS_PASSWORD 16
ensure_secret ADMIN_PASSWORD 8
umask 022
set -a; . "$SECRETS"; set +a

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:$PORT}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. QPixel only answers on that address; until then it answers on localhost."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export PUBLIC_URL=${PUBLIC_URL%/}
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}
case $PUBLIC_URL in
  https://*) [ "${hostport##*:}" = 443 ] && hostport=${hostport%:443} ;;
  http://*)  [ "${hostport##*:}" = 80 ] && hostport=${hostport%:80} ;;
esac
export COMMUNITY_HOST=$hostport
export ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
export COMMUNITY_NAME=${COMMUNITY_NAME:-Q&A}

# ---- folders ----
if [ ! -L "$APP/storage" ]; then
  rm -rf "$APP/storage"
  ln -s "$DATA/storage" "$APP/storage"
fi
mkdir -p "$APP/tmp/pids" "$APP/log"
chown -R qpixel:qpixel "$DATA/storage" "$APP/tmp" "$APP/log"
chown -R mysql:mysql "$DATA/mysql" /run/mysqld
chown -R redis:redis "$DATA/redis"
cat > /etc/redis/icestore.conf <<CONF
bind 127.0.0.1
port 6379
dir $DATA/redis
appendonly no
daemonize no
logfile ""
requirepass $REDIS_PASSWORD
CONF
chown redis:redis /etc/redis/icestore.conf
chmod 600 /etc/redis/icestore.conf

# ---- MariaDB and Redis for the setup below ----
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
fi
setpriv --reuid=mysql --regid=mysql --init-groups mariadbd --no-defaults --datadir="$DATA/mysql" \
  --socket=/run/mysqld/mysqld.sock --bind-address=127.0.0.1 --port=3306 --skip-name-resolve \
  --character-set-server=utf8mb4 --collation-server=utf8mb4_unicode_ci >/dev/null 2>&1 &
setpriv --reuid=redis --regid=redis --init-groups redis-server /etc/redis/icestore.conf >/dev/null 2>&1 &
for _ in $(seq 120); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS qpixel CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'qpixel'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'qpixel'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON qpixel.* TO 'qpixel'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

rails() { ( cd "$APP" && setpriv --reuid=qpixel --regid=qpixel --init-groups bundle exec rails "$@" ); }
if [ ! -f "$DATA/.icestore-db-ready" ]; then
  log "first start: creating QPixel's tables (a few minutes)"
  rails db:schema:load
  rails r db/scripts/create_tags_path_view.rb
  rails db:migrate
  rails r /opt/icestore/setup.rb
  UPDATE_POSTS=true rails db:seed
  touch "$DATA/.icestore-db-ready"
else
  rails db:migrate
  rails r /opt/icestore/setup.rb
  rails db:seed
fi

redis-cli -a "$REDIS_PASSWORD" --no-auth-warning shutdown nosave >/dev/null 2>&1 || true
mariadb-admin --socket=/run/mysqld/mysqld.sock -u root shutdown
wait

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add EMAIL "$ADMIN_EMAIL"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "Sign in with the email and this first password, made for your install. Change it under your profile, Edit profile, Account."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/robots.txt &

exec "$@"
