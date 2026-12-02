#!/bin/bash
# Starts one Blinko service for supervisord. Usage: blinko-svc <name>
set -euo pipefail
svc=${1:?usage: blinko-svc <name>}

PGBIN=/usr/libexec/postgresql17

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  blinko)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[blinko] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the blinko role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE blinko PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    # Upstream's own start: migrations and seed, then the server on 1111.
    exec docker-entrypoint.sh /bin/sh -c ./start.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
