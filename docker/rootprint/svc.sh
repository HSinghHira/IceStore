#!/bin/bash
# Starts one Rootprint service for supervisord. Usage: rootprint-svc <name>
set -euo pipefail
svc=${1:?usage: rootprint-svc <name>}

PGBIN=/usr/lib/postgresql/17/bin

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[rootprint] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE rootprint PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    chown 1000:1000 "/proc/$$/fd/1" "/proc/$$/fd/2" || true
    exec setpriv --reuid=1000 --regid=1000 --init-groups /usr/local/bin/docker-entrypoint.sh bun run apps/api/dist/app.js
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
