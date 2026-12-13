#!/bin/bash
# Starts one plMail service for supervisord. Usage: plmail-svc <name>
set -euo pipefail
svc=${1:?usage: plmail-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

PGBIN=/usr/lib/postgresql/18/bin
PGDATA_DIR=${PLMAIL_PGDATA:-/var/lib/plmail/postgres}
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
pg_up() { as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; }

case $svc in
  postgres)
    # The same settings upstream's compose file gives its database.
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D "$PGDATA_DIR" -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql \
      -c shared_preload_libraries=pg_stat_statements -c pg_stat_statements.track=top
    ;;
  plmail)
    deadline=$((SECONDS + 600))
    until pg_up; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the app role's password the same as generated.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE ${POSTGRES_USER} PASSWORD '${POSTGRES_PASSWORD}';" >/dev/null
    cd /app
    # Upstream's entrypoint and CMD: with APP_ALL_IN_ONE=1 it migrates, makes
    # the remaining keys and becomes `php bin/console app:work`, which runs
    # the web server on :80 and everything else.
    exec docker-entrypoint frankenphp run --config /etc/frankenphp/Caddyfile
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
