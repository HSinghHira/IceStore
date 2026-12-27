#!/bin/bash
# Starts one Onetime Secret service for supervisord. Usage: ots-svc <name>
set -euo pipefail
svc=${1:?usage: ots-svc <name>}
as_app() { setpriv --reuid=appuser --regid=appuser --init-groups "$@"; }

case $svc in
  redis)
    exec setpriv --reuid=appuser --regid=appuser --init-groups /usr/bin/redis-server \
      --bind 127.0.0.1 --port 6379 --protected-mode yes \
      --dir /data/redis --appendonly yes --save "60 1" --daemonize no
    ;;
  ots)
    deadline=$((SECONDS + 300))
    until redis-cli -h 127.0.0.1 -p 6379 ping >/dev/null 2>&1; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[ots] gave up waiting for Redis"; exit 1; }
      sleep 1
    done
    cd /app
    exec setpriv --reuid=appuser --regid=appuser --init-groups /app/bin/entrypoint.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
