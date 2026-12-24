#!/bin/bash
# Starts one Infisical service for supervisord. Usage: infisical-svc <name>
set -euo pipefail
svc=${1:?usage: infisical-svc <name>}

PGBIN=$(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1)

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[infisical] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the infisical role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE infisical PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /backend
    exec setpriv --reuid=1001 --regid=1001 --clear-groups docker-entrypoint.sh ./standalone-entrypoint.sh
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups /usr/bin/redis-server --bind 127.0.0.1 --port 6379 \
      --dir /data/redis --appendonly yes --protected-mode yes
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
