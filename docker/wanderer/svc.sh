#!/bin/bash
# Starts one wanderer service for supervisord. Usage: wanderer-svc <name>
set -euo pipefail
svc=${1:?usage: wanderer-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

wait_for() {
  deadline=$((SECONDS + 600))
  until curl -fsS -o /dev/null "$1"; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for $1"; exit 1; }
    sleep 2
  done
}

case $svc in
  search)
    cd /data/meili
    exec meilisearch --http-addr 127.0.0.1:7700 --env production \
      --db-path /data/meili/data.ms --dump-dir /data/meili/dumps \
      --snapshot-dir /data/meili/snapshots --no-analytics --log-level WARN
    ;;
  db)
    wait_for http://127.0.0.1:7700/health
    # PocketBase reads its mail templates and first data from its own folder.
    cd /opt/wanderer-db
    exec ./pocketbase serve --http=127.0.0.1:8090 --dir=/data/pb_data
    ;;
  web)
    wait_for http://127.0.0.1:8090/api/health
    cd /app
    exec docker-entrypoint.sh npm run start
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
