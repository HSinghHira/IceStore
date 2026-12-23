#!/bin/bash
# Starts one Hive-Pal service for supervisord. Usage: hive-pal-svc <db|app>
set -euo pipefail
svc=${1:?usage: hive-pal-svc <db|app>}
PGBIN=/usr/libexec/postgresql17
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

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
    # Keep the role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE hivepal PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    # Upstream's entrypoint: migrations, admin seeding, then the server.
    exec /app/docker-entrypoint.sh node apps/backend/dist/src/main.js
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
