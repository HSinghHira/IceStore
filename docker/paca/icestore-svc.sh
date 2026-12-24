#!/bin/sh
# Starts one Paca service for supervisord (see supervisord.conf). Settings
# come from the environment icestore-init exported.
set -eu
wait_tcp() { # port seconds
  i=0
  until nc -z 127.0.0.1 "$1" 2>/dev/null; do
    i=$((i+1)); [ "$i" -gt "$2" ] && { echo "port $1 did not open"; exit 1; }
    sleep 1
  done
}
case $1 in
  postgres)
    exec su-exec postgres /usr/libexec/postgresql16/postgres -D /data/postgres -c listen_addresses=127.0.0.1 -c unix_socket_directories=/run/postgresql
    ;;
  valkey)
    exec su-exec valkey valkey-server --bind 127.0.0.1 --port 6379 --dir /data/valkey \
      --appendonly yes --requirepass "$VALKEY_PASSWORD" --protected-mode yes
    ;;
  rustfs)
    export RUSTFS_ACCESS_KEY=$STORAGE_ACCESS_KEY_ID RUSTFS_SECRET_KEY=$STORAGE_SECRET_ACCESS_KEY
    export RUSTFS_ADDRESS=127.0.0.1:9000 RUSTFS_CONSOLE_ENABLE=false RUSTFS_VOLUMES=/data/rustfs
    export RUSTFS_OBS_LOGGER_LEVEL=warn RUSTFS_OBS_LOG_DIRECTORY=/data/rustfs-logs
    exec su-exec app rustfs /data/rustfs
    ;;
  api)
    wait_tcp 5432 300; wait_tcp 6379 300; wait_tcp 9000 300
    cd /app
    exec su-exec app ./api
    ;;
  realtime)
    wait_tcp 8080 600
    cd /opt/realtime
    export PORT=3001 BUN_RUNTIME_TRANSPILER_CACHE_PATH=0 NODE_ENV=production
    exec su-exec app bun run src/index.ts
    ;;
  gateway)
    wait_tcp 8080 600
    export HOME=/data/caddy XDG_DATA_HOME=/data/caddy XDG_CONFIG_HOME=/data/caddy
    exec caddy run --config /etc/icestore/Caddyfile --adapter caddyfile
    ;;
esac
echo "unknown service $1"; exit 1
