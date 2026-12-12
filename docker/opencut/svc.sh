#!/bin/bash
# Starts one OpenCut service for supervisord. Usage: opencut-svc <name>
set -euo pipefail
svc=${1:?usage: opencut-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

PGBIN=/usr/libexec/postgresql17
AS_OPENCUT=(setpriv --reuid=opencut --regid=opencut --init-groups)

# wait_for <what> <test command...>: up to 15 minutes, then supervisord restarts us
wait_for() {
  local what=$1 deadline=$((SECONDS + 900)); shift
  until "$@" >/dev/null 2>&1; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for $what"; exit 1; }
    sleep 2
  done
}
pg_up() { "$PGBIN/pg_isready" -h 127.0.0.1 -p 5432 -q; }
redis_up() { redis-cli -h 127.0.0.1 -p 6379 ping | grep -q PONG; }
srh_up() { curl -sS -o /dev/null -m 5 http://127.0.0.1:8079/; }
web_up() { curl -fsS -o /dev/null -m 5 http://127.0.0.1:3000/api/health; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" -D /data/postgres \
      -c listen_addresses=127.0.0.1 -c unix_socket_directories=/run/postgresql
    ;;
  redis)
    # Upstream runs redis:7-alpine with no settings; here it keeps its
    # snapshot in /data/redis (only rate-limit counters live there).
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server \
      --bind 127.0.0.1 --port 6379 --dir /data/redis --protected-mode yes
    ;;
  srh)
    # serverless-redis-http, the whole upstream image in /opt/rootfs/srh,
    # started with its own settings plus upstream's SRH_* values.
    wait_for Redis redis_up
    mapfile -t image_env < /opt/icestore/srh.env
    exec env -i "${image_env[@]}" HOME=/tmp \
      SRH_MODE=env SRH_TOKEN="$SRH_TOKEN" SRH_CONNECTION_STRING=redis://127.0.0.1:6379 SRH_PORT=8079 \
      chroot /opt/rootfs/srh /bin/sh -c 'cd /app && exec _build/prod/rel/prod/bin/prod start'
    ;;
  web)
    # Upstream's compose never makes the tables (its .env workflow uses
    # drizzle-kit push), so the ones in apps/web/src/db/schema.ts are made
    # here, on every start, only when missing.
    wait_for PostgreSQL pg_up
    PGPASSWORD=${DATABASE_URL#*://opencut:}; PGPASSWORD=${PGPASSWORD%%@*}
    # The role and database, checked on every start (the socket login is
    # trusted): a first start that stopped half-way, or a lost
    # state/secrets.env with the database kept, still ends up working.
    as_pg_psql() { setpriv --reuid=postgres --regid=postgres --init-groups \
      "$PGBIN/psql" -h /run/postgresql -U postgres -v ON_ERROR_STOP=1 -qAt "$@"; }
    as_pg_psql -v pw="$PGPASSWORD" <<'SQL'
SELECT 'CREATE ROLE opencut LOGIN' WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'opencut') \gexec
ALTER ROLE opencut LOGIN PASSWORD :'pw';
SQL
    if [ "$(as_pg_psql -c "SELECT 1 FROM pg_database WHERE datname = 'opencut'")" != 1 ]; then
      as_pg_psql -c "CREATE DATABASE opencut OWNER opencut;"
    fi
    PGPASSWORD=$PGPASSWORD PGOPTIONS="-c client_min_messages=warning" "$PGBIN/psql" -h 127.0.0.1 -U opencut -d opencut -v ON_ERROR_STOP=1 -q \
      -f /opt/icestore/schema.sql
    wait_for "the Redis REST bridge" srh_up
    export HOSTNAME=127.0.0.1 PORT=3000
    exec "${AS_OPENCUT[@]}" bun apps/web/server.js
    ;;
  gateway)
    wait_for "the web server" web_up
    exec nginx -c /etc/nginx/icestore.conf -g 'daemon off;'
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
