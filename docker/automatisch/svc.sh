#!/bin/bash
# Starts one Automatisch service for supervisord. Usage: automatisch-svc <name>
set -euo pipefail
svc=${1:?usage: automatisch-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

PGBIN=/usr/libexec/postgresql17
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
pg_up() { as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; }
wait_for() {
  deadline=$((SECONDS + 600))
  until "$@"; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting"; exit 1; }
    sleep 2
  done
}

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
    wait_for pg_up
    # Keep the role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE automatisch PASSWORD '${POSTGRES_PASSWORD}';" >/dev/null
    # Upstream's entrypoint: migrations, the first admin (seed), then the app.
    cd /automatisch
    exec sh /entrypoint.sh
    ;;
  worker)
    # After the app has run its migrations.
    wait_for curl -fsS -o /dev/null http://127.0.0.1:3000/
    cd /automatisch
    WORKER=true exec sh /entrypoint.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
