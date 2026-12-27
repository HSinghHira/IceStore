#!/bin/bash
# Starts one Nimbus service for supervisord. Usage: nimbus-svc <name>
set -euo pipefail
svc=${1:?usage: nimbus-svc <name>}

PGBIN=/usr/libexec/postgresql18
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  nimbus)
    deadline=$((SECONDS + 600))
    until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[nimbus] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the nimbus role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE nimbus PASSWORD '${DB_PASSWORD}';" >/dev/null
    # Upstream's start script: secrets, checks, then its own supervisord
    # (nginx on 3000, the API and the web app).
    exec /entrypoint.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
