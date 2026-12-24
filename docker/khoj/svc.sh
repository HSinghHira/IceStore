#!/bin/bash
# Starts one Khoj service for supervisord. Usage: khoj-svc <name>
set -euo pipefail
svc=${1:?usage: khoj-svc <name>}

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
      [ "$SECONDS" -lt "$deadline" ] || { echo "[khoj] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the khoj role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE khoj PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    exec python3 src/khoj/main.py --host=0.0.0.0 --port=42110 --anonymous-mode --non-interactive
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
