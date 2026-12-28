#!/bin/bash
# Starts one GymCoach service for supervisord. Usage: gymcoach-svc <name>
set -euo pipefail
svc=${1:?usage: gymcoach-svc <name>}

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
      [ "$SECONDS" -lt "$deadline" ] || { echo "[gymcoach] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE gymcoach PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    chown 1001:65533 "/proc/$$/fd/1" "/proc/$$/fd/2" || true
    exec setpriv --reuid=1001 --regid=65533 --init-groups gymcoach-entrypoint.sh node server.js
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
