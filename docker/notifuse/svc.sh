#!/bin/bash
# Starts one Notifuse service for supervisord. Usage: notifuse-svc <name>
set -euo pipefail
svc=${1:?usage: notifuse-svc <name>}

PGBIN=/usr/libexec/postgresql18

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[notifuse] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the notifuse role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE notifuse PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    exec /app/server
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
