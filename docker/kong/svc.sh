#!/bin/bash
# Starts one Kong Gateway service for supervisord. Usage: kong-svc <name>
set -euo pipefail
svc=${1:?usage: kong-svc <name>}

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
      [ "$SECONDS" -lt "$deadline" ] || { echo "[kong] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the kong role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE kong PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /
    setpriv --reuid=kong --regid=kong --init-groups kong migrations bootstrap || true
    setpriv --reuid=kong --regid=kong --init-groups kong migrations up
    setpriv --reuid=kong --regid=kong --init-groups kong migrations finish
    exec setpriv --reuid=kong --regid=kong --init-groups /entrypoint.sh kong docker-start
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
