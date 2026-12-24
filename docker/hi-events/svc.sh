#!/bin/bash
# Starts one Hi.Events service for supervisord. Usage: hi-events-svc <name>
set -euo pipefail
svc=${1:?usage: hi-events-svc <name>}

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
      [ "$SECONDS" -lt "$deadline" ] || { echo "[hi-events] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the hievents role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE hievents PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    exec /startup.sh
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups /usr/bin/redis-server --bind 127.0.0.1 --port 6379 \
      --dir /data/redis --appendonly yes --protected-mode yes
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
