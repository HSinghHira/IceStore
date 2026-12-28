#!/bin/sh
# IceStore start script for SOCKS5 Proxy Server. Runs as root, once per start:
#   - starts Redis (users and traffic statistics) with its data in /data/redis;
#   - REQUIRE_AUTH blank means 1, so only users with a password can connect;
#   - first start: creates the user PROXY_USER (default proxy) with a random
#     password, saved in /data/.icestore-proxy-password and shown in the
#     CREDENTIALS box.
#   - Every blank variable is dropped, so the proxy uses its default.
set -eu

DATA=/data
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done
: "${REQUIRE_AUTH:=1}" "${LOG_LEVEL:=INFO}"
export REQUIRE_AUTH LOG_LEVEL APP_PORT=${APP_PORT:-1080}
export REDIS_HOST=127.0.0.1 REDIS_PORT=6379 REDIS_DB=0

mkdir -p "$DATA/redis"
chown -R redis:redis "$DATA/redis"
redis-server --bind 127.0.0.1 --port 6379 --dir "$DATA/redis" --appendonly yes \
  --save 60 1 --daemonize yes --logfile "" --protected-mode yes
i=0
until redis-cli -h 127.0.0.1 ping >/dev/null 2>&1; do
  i=$((i + 1)); [ "$i" -lt 60 ] || { log "Redis did not start"; exit 1; }
  sleep 0.5
done

PW_FILE=$DATA/.icestore-proxy-password
user=${PROXY_USER:-proxy}
if [ ! -s "$PW_FILE" ]; then
  pw=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')
  if [ "$(printf '%s' "$pw" | node scripts/icestore-adduser.mjs "$user")" = created ]; then
    umask 077
    printf '%s' "$pw" > "$PW_FILE"
    printf '%s' "$user" > "$DATA/.icestore-proxy-user"
    umask 022
    log "first start: created the proxy user $user"
  fi
fi
[ ! -s "$DATA/.icestore-proxy-user" ] || user=$(cat "$DATA/.icestore-proxy-user")

cred_reset
cred_add PROXY "socks5://<your ZimaOS IP>:8449"
if [ -s "$PW_FILE" ]; then
  cred_add USER "$user"
  cred_add PASSWORD "$(cat "$PW_FILE")"
fi
cred_note "More users: open a terminal for the app and run node scripts/create-user.js"
CRED_DELAY=5 /usr/local/lib/icestore/credentials.sh &

exec "$@"
