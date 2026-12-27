#!/bin/bash
# Starts one Flare service for supervisord. Usage: flare-svc <name>
set -euo pipefail
svc=${1:?usage: flare-svc <name>}

PGBIN=/usr/lib/postgresql/17/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  flare)
    deadline=$((SECONDS + 600))
    until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[flare] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the flare role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE flare PASSWORD '${DB_PASSWORD}';" >/dev/null
    # Upstream's entrypoint (folders, then user 1001) and start script
    # (migrations, then the server on 3000).
    cd /app
    exec /entrypoint.sh /app/start.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
