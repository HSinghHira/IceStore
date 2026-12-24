#!/bin/bash
# Starts one Plane service for supervisord (see supervisord.conf). Settings
# come from the environment icestore-init exported.
set -eu
wait_tcp() { # port seconds
  local i=0
  until nc -z 127.0.0.1 "$1" 2>/dev/null; do
    i=$((i+1)); [ "$i" -gt "$2" ] && { echo "port $1 did not open"; exit 1; }
    sleep 1
  done
}
case $1 in
  postgres)
    exec su-exec postgres /usr/libexec/postgresql17/postgres -D /data/postgres \
      -c listen_addresses=127.0.0.1 -c unix_socket_directories=/run/postgresql
    ;;
  valkey)
    exec su-exec valkey valkey-server --bind 127.0.0.1 --port 6379 --dir /data/valkey \
      --appendonly yes --requirepass "$VALKEY_PASSWORD" --protected-mode yes
    ;;
  rustfs)
    export RUSTFS_ACCESS_KEY=$AWS_ACCESS_KEY_ID RUSTFS_SECRET_KEY=$AWS_SECRET_ACCESS_KEY
    export RUSTFS_ADDRESS=127.0.0.1:9000 RUSTFS_CONSOLE_ENABLE=false RUSTFS_VOLUMES=/data/rustfs
    export RUSTFS_OBS_LOGGER_LEVEL=warn RUSTFS_OBS_LOG_DIRECTORY=/data/logs/rustfs
    mkdir -p /data/logs/rustfs
    exec rustfs /data/rustfs
    ;;
  migrator|api|worker|beat)
    wait_tcp 5432 300; wait_tcp 6379 300
    if [ "$1" = api ]; then wait_tcp 9000 300; export PORT=3004; fi
    cd /app/backend
    exec ./bin/docker-entrypoint-"$1".sh
    ;;
  space)
    cd /app/space/apps/space
    export PORT=3002 HOSTNAME=127.0.0.1
    exec ./node_modules/.bin/react-router-serve ./build/server/index.js
    ;;
  live)
    wait_tcp 6379 300
    export PORT=3005 HOSTNAME=127.0.0.1
    exec node /app/live/apps/live
    ;;
  proxy)
    cd /app/proxy
    exec caddy run --config /app/proxy/Caddyfile --adapter caddyfile
    ;;
  *) echo "unknown service $1"; exit 1 ;;
esac
