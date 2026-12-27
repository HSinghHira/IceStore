#!/bin/bash
# IceStore start script for Misago. Runs as root, once per start:
#
#   - /data/secrets.env: Django's secret key, the database and Redis
#     passwords and the admin's first password, made on first start.
#   - PostgreSQL in /data/postgresql with a misago database and user,
#     Redis in /data/redis, uploads and avatars in /data/media.
#   - every start: upstream's migrations, then setup.py, which makes the
#     admin on first start and writes PUBLIC_URL into the forum's address
#     setting (links in emails use it).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PORT=7537
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
APP=/opt/misago
PGBIN=$(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1)

mkdir -p "$DATA/postgresql" "$DATA/redis" "$DATA/media" "$DATA/userdata" /run/postgresql
umask 077
touch "$SECRETS"
ensure_secret SECRET_KEY 40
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
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. Sign-in forms and links in emails use it."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export PUBLIC_URL=${PUBLIC_URL%/}
export ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
export ADMIN_USERNAME=${ADMIN_USERNAME:-admin}

chown -R misago:misago "$DATA/media" "$DATA/userdata"
chown -R postgres:postgres "$DATA/postgresql" /run/postgresql
chmod 700 "$DATA/postgresql"
chown -R redis:redis "$DATA/redis"
cat > /etc/redis/icestore.conf <<CONF
bind 127.0.0.1
port 6379
dir $DATA/redis
daemonize no
logfile ""
requirepass $REDIS_PASSWORD
CONF
chown redis:redis /etc/redis/icestore.conf
chmod 600 /etc/redis/icestore.conf

# ---- PostgreSQL and Redis for the setup below ----
pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
if [ ! -f "$DATA/postgresql/PG_VERSION" ]; then
  log "first start: creating the database"
  pwfile=$(mktemp)
  echo "$DB_PASSWORD" > "$pwfile"
  chown postgres "$pwfile"
  pg "$PGBIN/initdb" -D "$DATA/postgresql" -E UTF8 --locale=C.UTF-8 -A scram-sha-256 -U postgres \
    --pwfile="$pwfile" >/dev/null
  rm -f "$pwfile"
fi
pg "$PGBIN/pg_ctl" -D "$DATA/postgresql" -w -t 120 -l /tmp/pg-setup.log \
  -o "-c listen_addresses=127.0.0.1 -c unix_socket_directories=/run/postgresql" start >/dev/null
setpriv --reuid=redis --regid=redis --init-groups redis-server /etc/redis/icestore.conf >/dev/null 2>&1 &
export PGPASSWORD=$DB_PASSWORD
psql_() { "$PGBIN/psql" -h 127.0.0.1 -U postgres -v ON_ERROR_STOP=1 -qAt "$@"; }
if [ -z "$(psql_ -c "SELECT 1 FROM pg_roles WHERE rolname='misago'")" ]; then
  psql_ -c "CREATE ROLE misago LOGIN PASSWORD '$DB_PASSWORD'"
fi
psql_ -c "ALTER ROLE misago PASSWORD '$DB_PASSWORD'"
psql_ -c "ALTER ROLE postgres PASSWORD '$DB_PASSWORD'"
if [ -z "$(psql_ -c "SELECT 1 FROM pg_database WHERE datname='misago'")" ]; then
  psql_ -c "CREATE DATABASE misago OWNER misago"
fi
unset PGPASSWORD

as_misago() { ( cd "$APP" && setpriv --reuid=misago --regid=misago --init-groups "$@" ); }
log "running migrations"
as_misago python manage.py migrate --noinput -v0
as_misago python /opt/icestore/setup.py

redis-cli -a "$REDIS_PASSWORD" --no-auth-warning shutdown nosave >/dev/null 2>&1 || true
pg "$PGBIN/pg_ctl" -D "$DATA/postgresql" -w -m fast stop >/dev/null
wait

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add USER "$ADMIN_USERNAME"
cred_add PASSWORD "$ADMIN_PASSWORD"
cred_note "This is the admin's first password, made for your install. Change it under your avatar, Change e-mail or password. The admin control panel is at /admincp/."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &

exec "$@"
