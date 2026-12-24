#!/bin/bash
# Starts one Teable service for supervisord. Usage: teable-svc <name>
set -euo pipefail
svc=${1:?usage: teable-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

PGBIN=/usr/lib/postgresql/15/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
pg_up() { as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server \
      --bind 127.0.0.1 --port 6379 --dir /data/redis --appendonly yes \
      --requirepass "$REDIS_PASSWORD" --daemonize no
    ;;
  teable)
    deadline=$((SECONDS + 600))
    until pg_up; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE teable PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    exec scripts/start.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
