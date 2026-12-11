#!/bin/bash
# Starts one HelpDesk service for supervisord. Usage: helpdesk-svc <name>
set -euo pipefail
svc=${1:?usage: helpdesk-svc <name>}

PGBIN=/usr/lib/postgresql/18/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

case $svc in
  postgres)
    mkdir -p /run/postgresql && chown postgres:postgres /run/postgresql
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  api)
    deadline=$((SECONDS + 600))
    until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[api] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the helpdesk role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE helpdesk PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app/api
    # Runs the database migrations, then serves the API on 3000.
    exec setpriv --reuid=node --regid=node --init-groups node dist/main.js
    ;;
  nginx)
    exec nginx -g 'daemon off;'
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
