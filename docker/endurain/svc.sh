#!/bin/bash
# Starts one Endurain service for supervisord. Usage: endurain-svc <name>
set -euo pipefail
svc=${1:?usage: endurain-svc <name>}

PGBIN=/usr/libexec/postgresql17

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[endurain] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the endurain role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE endurain PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app/backend
    exec setpriv --reuid=1000 --regid=1000 --clear-groups /docker-entrypoint.d/start.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
