#!/bin/bash
# Starts one Medusa service for supervisord. Usage: medusajs-svc <name>
set -euo pipefail
svc=${1:?usage: medusajs-svc <name>}

PGBIN=/usr/lib/postgresql/17/bin

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  redis)
    mkdir -p /data/redis
    chown redis:redis /data/redis 2>/dev/null || true
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server --bind 127.0.0.1 --port 6379 \
      --dir /data/redis --appendonly yes --save "" --protected-mode yes
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[medusajs] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE medusa PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /srv/medusa/.medusa/server
    chown node:node "/proc/$$/fd/1" "/proc/$$/fd/2" || true
    exec setpriv --reuid=node --regid=node --init-groups /usr/local/bin/medusajs-run
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
