#!/bin/bash
# Starts one 4ga Boards service for supervisord. Usage: 4ga-boards-svc <db|app>
set -euo pipefail
svc=${1:?usage: 4ga-boards-svc <db|app>}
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
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE boards PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    # Upstream's start script, as root: it maps the node user to PUID/PGID,
    # fixes folder ownership, then runs migrations, the seed and the server
    # as node.
    exec docker-entrypoint.sh ./start.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
