#!/bin/bash
# Starts one mindwendel service for supervisord. Usage: mindwendel-svc <name>
set -euo pipefail
svc=${1:?usage: mindwendel-svc <name>}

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
      [ "$SECONDS" -lt "$deadline" ] || { echo "[mindwendel] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the mindwendel role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE mindwendel PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    exec setpriv --reuid=nobody --regid=nobody --clear-groups /app/bin/server
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
