#!/bin/bash
# Starts one SnowShare service for supervisord. Usage: snowshare-svc <db|app>
set -euo pipefail
svc=${1:?usage: snowshare-svc <db|app>}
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
      -c "ALTER ROLE snowshare PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    # Upstream's own start: migrations, then the server, as its user.
    exec setpriv --reuid=snowshare --regid=snowshare --init-groups sh -c \
      'npx prisma migrate deploy && exec npx tsx server.js'
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
