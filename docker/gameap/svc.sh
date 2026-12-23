#!/bin/bash
# Starts one GameAP service for supervisord. Usage: gameap-svc <name>
set -euo pipefail
svc=${1:?usage: gameap-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

PGBIN=/usr/libexec/postgresql17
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
      -c "ALTER ROLE gameap PASSWORD '${POSTGRES_PASSWORD}';" >/dev/null
    # GameAP keeps its gRPC certificates and plugin cache under its home.
    cd /var/lib/gameap
    exec setpriv --reuid=gameap --regid=gameap --init-groups /usr/bin/gameap
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
