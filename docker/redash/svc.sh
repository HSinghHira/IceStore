#!/bin/bash
# Starts one Redash service for supervisord. Usage: redash-svc <name>
set -euo pipefail
svc=${1:?usage: redash-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

PGBIN=/usr/lib/postgresql/17/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
as_redash() { setpriv --reuid=redash --regid=redash --init-groups "$@"; }
pg_up() { as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; }
wait_for() {   # wait_for <what> <command...>
  local what=$1; shift
  local deadline=$((SECONDS + 600))
  until "$@" >/dev/null 2>&1; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for $what"; exit 1; }
    sleep 2
  done
}
tables_ready() { [ -e /run/redash-tables-ready ]; }

cd /app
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
  tables)
    # One-shot: make the tables on a new database, upgrade them otherwise.
    rm -f /run/redash-tables-ready
    wait_for PostgreSQL pg_up
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE redash PASSWORD '${DB_PASSWORD}';" >/dev/null
    have=$(as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -d redash -tAc \
      "SELECT to_regclass('public.organizations') IS NOT NULL")
    if [ "$have" = t ]; then
      echo "upgrading the tables"
      as_redash /app/manage.py db upgrade
    else
      echo "first start: creating the tables"
      as_redash /app/manage.py database create_tables
    fi
    touch /run/redash-tables-ready
    exit 0
    ;;
  server)
    wait_for "the tables" tables_ready
    exec setpriv --reuid=redash --regid=redash --init-groups /app/bin/docker-entrypoint server
    ;;
  scheduler)
    wait_for "the tables" tables_ready
    exec setpriv --reuid=redash --regid=redash --init-groups /app/manage.py rq scheduler
    ;;
  worker)
    wait_for "the tables" tables_ready
    exec setpriv --reuid=redash --regid=redash --init-groups \
      /app/manage.py rq worker queries scheduled_queries schemas periodic emails default
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
