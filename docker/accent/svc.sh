#!/bin/bash
# Starts one Accent service for supervisord. Usage: accent-svc postgres|app
set -euo pipefail
svc=${1:?usage: accent-svc <name>}

PGBIN=$(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1)
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" -D /data/postgres \
      -c listen_addresses=127.0.0.1 -c port=5432 -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # keep the role's password the same as /data/secrets.env
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE accent PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /opt/accent
    # upstream's entrypoint: migrate, seed, then start the release
    exec setpriv --reuid=nobody --regid=nogroup --clear-groups /usr/local/bin/docker-entrypoint.sh start
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
