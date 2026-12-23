#!/bin/bash
# Starts one Usertour service for supervisord. Usage: usertour-svc <name>
set -euo pipefail
svc=${1:?usage: usertour-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

PGBIN=/usr/lib/postgresql/17/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
pg_up() { as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server \
      --bind 127.0.0.1 --port 6379 --dir /data/redis --appendonly yes --protected-mode yes
    ;;
  app)
    deadline=$((SECONDS + 600))
    until pg_up; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE usertour PASSWORD '${DB_PASS}';" >/dev/null
    cd /app
    # start.sh starts nginx in the background; after a restart of this
    # program the old one is still there, so stop it first.
    nginx -s quit 2>/dev/null && sleep 1 || true
    # Upstream's start script: nginx on 80, migrations, seed, then the server.
    exec docker-entrypoint.sh /app/scripts/start.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
