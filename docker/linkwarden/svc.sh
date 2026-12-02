#!/bin/bash
# Starts one Linkwarden service for supervisord. Usage: linkwarden-svc <name>
set -euo pipefail
svc=${1:?usage: linkwarden-svc <name>}

PGBIN=/usr/lib/postgresql/15/bin

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /icestore/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  linkwarden)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[linkwarden] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the linkwarden role's password the same as /icestore/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE linkwarden PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /data
    # Upstream's own start: migrations, then the web app and the archiving worker.
    export PATH=/data/node_modules/.bin:$PATH
    prisma migrate deploy --schema=/data/packages/prisma/schema.prisma
    exec concurrently -k -n web,worker "cd /data/apps/web && exec next start" "cd /data/apps/worker && exec tsx worker.ts"
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
