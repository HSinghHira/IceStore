#!/bin/bash
# Starts one Razzoozle service for supervisord. Usage: razzoozle-svc <db|app>
set -euo pipefail
svc=${1:?usage: razzoozle-svc <db|app>}
PGBIN=/usr/lib/postgresql/17/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
as_app() { setpriv --reuid=appuser --regid=appuser --init-groups "$@"; }

case $svc in
  db)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # the database password may have been changed in the app settings
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE razzoozle PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /home/appuser
    # upstream's own one-shot migration step, then the server
    as_app /usr/local/bin/razzoozle-server migrate
    exec setpriv --reuid=appuser --regid=appuser --init-groups /usr/local/bin/razzoozle-server
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
