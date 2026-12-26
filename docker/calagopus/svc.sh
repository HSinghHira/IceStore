#!/bin/bash
# Starts one Calagopus service for supervisord. Usage: calagopus-svc <name>
set -euo pipefail
svc=${1:?usage: calagopus-svc <name>}

PGBIN=/usr/libexec/postgresql18
pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  panel)
    deadline=$((SECONDS + 600))
    until pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[panel] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the panel role's password the same as /data/secrets.env.
    pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE panel PASSWORD '${DB_PASSWORD}';" >/dev/null
    # Upstream's server: runs its migrations (DATABASE_MIGRATE), then serves.
    exec /usr/bin/panel-rs
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
