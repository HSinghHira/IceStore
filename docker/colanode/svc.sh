#!/bin/bash
# Starts one Colanode service for supervisord. Usage: colanode-svc <name>
set -euo pipefail
svc=${1:?usage: colanode-svc <name>}

PGBIN=/usr/libexec/postgresql18

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  valkey)
    chown valkey:valkey /data/valkey 2>/dev/null || true
    exec setpriv --reuid=valkey --regid=valkey --init-groups valkey-server --bind 127.0.0.1 --port 6379 \
      --dir /data/valkey --appendonly yes --save "" --protected-mode yes
    ;;
  server)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[colanode] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env, and make sure
    # pgvector is there (the migrations need it; only a superuser can add it).
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE colanode PASSWORD '${DB_PASSWORD}';" >/dev/null
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -d colanode -q -c "CREATE EXTENSION IF NOT EXISTS vector;" >/dev/null
    until nc -z 127.0.0.1 6379; do sleep 1; done
    cd /app
    chown node:node "/proc/$$/fd/1" "/proc/$$/fd/2" || true
    exec setpriv --reuid=node --regid=node --init-groups env CONFIG=/data/config.json NODE_ENV=production \
      node apps/server/dist/index.js
    ;;
  nginx)
    exec nginx -g 'daemon off; error_log /dev/stderr warn;'
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
