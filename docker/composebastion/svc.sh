#!/bin/bash
# Starts one ComposeBastion service for supervisord. Usage: composebastion-svc <name>
set -euo pipefail
svc=${1:?usage: composebastion-svc <name>}

PGBIN=/usr/libexec/postgresql16
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

wait_ready() {
  deadline=$((SECONDS + 600))
  until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432 && redis-cli -h 127.0.0.1 ping >/dev/null 2>&1; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "[$svc] gave up waiting for PostgreSQL and Redis"; exit 1; }
    sleep 2
  done
}

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server \
      --bind 127.0.0.1 --port 6379 --dir /data/redis --appendonly yes \
      --protected-mode yes
    ;;
  app)
    wait_ready
    # Keep the composebastion role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE composebastion PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    # The web app and API; it runs the database migrations as it starts.
    exec setpriv --reuid=1000 --regid=1000 --init-groups node apps/api/dist/server.js
    ;;
  worker)
    wait_ready
    # Give the web app time to finish its migrations first.
    deadline=$((SECONDS + 600))
    until curl -fsS -o /dev/null http://127.0.0.1:8080/api/health/ready; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[worker] gave up waiting for the web app"; exit 1; }
      sleep 3
    done
    cd /app
    exec setpriv --reuid=1000 --regid=1000 --init-groups node apps/api/dist/worker.js
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
