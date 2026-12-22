#!/bin/bash
# Starts one PeerTube service for supervisord. Usage: peertube-svc <name>
set -euo pipefail
svc=${1:?usage: peertube-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

PGBIN=/usr/lib/postgresql/17/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
pg_up() { as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; }
redis_up() { redis-cli -h 127.0.0.1 -p 6379 ping 2>/dev/null | grep -q PONG; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /db/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server \
      --bind 127.0.0.1 --port 6379 --dir /db/redis --save "300 10" \
      --appendonly no --protected-mode yes --daemonize no
    ;;
  peertube)
    deadline=$((SECONDS + 600))
    until pg_up && redis_up; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for PostgreSQL and Redis"; exit 1; }
      sleep 2
    done
    # Keep the peertube role's password the same as /db/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE peertube PASSWORD '${PEERTUBE_DB_PASSWORD}';" >/dev/null
    cd /app
    # PUBLIC_URL changed since the last start: move every local account,
    # channel and video to the new address (upstream's update-host script).
    last=/db/.public_url
    if [ -s "$last" ] && [ "$(cat "$last")" != "$PUBLIC_URL" ]; then
      echo "PUBLIC_URL changed from $(cat "$last") to $PUBLIC_URL: running update-host"
      if setpriv --reuid=peertube --regid=peertube --init-groups node dist/scripts/update-host.js; then
        echo "update-host finished"
      else
        echo "update-host failed (see above); PeerTube starts anyway"
      fi
    fi
    printf '%s\n' "$PUBLIC_URL" > "$last"
    exec setpriv --reuid=peertube --regid=peertube --init-groups node dist/server
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
