#!/bin/sh
# IceStore start script for vod2pod-rss.
#
# Starts the Redis cache that upstream runs as its own container, then
# runs vod2pod in the foreground. If Redis stops, the container stops
# too, so Docker's restart policy brings both back together.
set -eu

mkdir -p /data/redis

# Redis on the loopback only, saving its file now and then like upstream
# ("--save 20 1").
redis-server --bind 127.0.0.1 --port "${REDIS_PORT:-6379}" \
  --dir /data/redis --save 20 1 --loglevel warning --protected-mode yes &
redis_pid=$!

i=0
until redis-cli -p "${REDIS_PORT:-6379}" ping >/dev/null 2>&1; do
  i=$((i + 1))
  if [ "$i" -gt 60 ]; then
    echo "[icestore] Redis did not start" >&2
    exit 1
  fi
  sleep 0.5
done

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: Redis answered, stopping"
  kill "$redis_pid"
  exit 0
fi

"$@" &
app_pid=$!

trap 'kill "$app_pid" "$redis_pid" 2>/dev/null' TERM INT

# Stop when either one stops.
while kill -0 "$app_pid" 2>/dev/null && kill -0 "$redis_pid" 2>/dev/null; do
  sleep 2
done
kill "$app_pid" "$redis_pid" 2>/dev/null || true
wait "$app_pid" 2>/dev/null || exit 1
