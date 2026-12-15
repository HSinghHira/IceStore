#!/bin/bash
# Starts one Hoppscotch service for supervisord. Usage: hoppscotch-svc <name>
set -euo pipefail
svc=${1:?usage: hoppscotch-svc <name>}

PGBIN=/usr/libexec/postgresql18
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
pg_up() { as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  hoppscotch)
    deadline=$((SECONDS + 600))
    until pg_up; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[hoppscotch] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the hoppscotch role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE hoppscotch PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /dist/backend
    # Upstream leaves migrations to a manual "prisma migrate deploy"; run it
    # on every start (it does nothing when the database is current).
    echo "[hoppscotch] running database migrations"
    ./node_modules/.bin/prisma migrate deploy
    # Upstream's own start: Caddy, the backend and the web app server.
    exec node /usr/src/app/aio_run.mjs
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
