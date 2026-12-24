#!/bin/bash
# Starts one Weblate service for supervisord. Usage: weblate-svc <name>
set -euo pipefail
svc=${1:?usage: weblate-svc <name>}

PGBIN=/usr/lib/postgresql/18/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

wait_db() {
  deadline=$((SECONDS + 600))
  until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for PostgreSQL"; exit 1; }
    sleep 2
  done
  # keep the weblate role's password the same as $DATA/secrets.env
  as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 -c "ALTER ROLE weblate PASSWORD '${DB_PASSWORD}';" >/dev/null
}

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" -D /icestore/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    wait_db
    cd /app
    # nginx inside reopens /dev/stderr; let the weblate user write to it.
    chown 1000 "/proc/$$/fd/1" "/proc/$$/fd/2"
    exec setpriv --reuid=1000 --regid=1000 --init-groups /app/bin/start runserver
    ;;
  redis)
    cd /app
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server --bind 127.0.0.1 --port 6379 --dir /icestore/redis --appendonly yes
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
