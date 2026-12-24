#!/bin/bash
# Starts one OpenBudgeteer service for supervisord. Usage: openbudgeteer-svc <name>
set -euo pipefail
svc=${1:?usage: openbudgeteer-svc <name>}

PGBIN=$(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1)
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

wait_db() {
  deadline=$((SECONDS + 600))
  until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for PostgreSQL"; exit 1; }
    sleep 2
  done
  # keep the openbudgeteer role's password the same as $DATA/secrets.env
  as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 -c "ALTER ROLE openbudgeteer PASSWORD '${DB_PASSWORD}';" >/dev/null
}

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    wait_db
    cd /app
    exec setpriv --reuid=1654 --regid=1654 --clear-groups dotnet OpenBudgeteer.dll
    ;;
  redis)
    cd /app
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server --bind 127.0.0.1 --port 6379 --dir /data/redis --appendonly yes
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
