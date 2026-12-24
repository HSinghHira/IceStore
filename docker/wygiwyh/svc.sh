#!/bin/bash
# Starts one WYGIWYH service for supervisord. Usage: wygiwyh-svc <name>
set -euo pipefail
svc=${1:?usage: wygiwyh-svc <name>}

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
      [ "$SECONDS" -lt "$deadline" ] || { echo "[wygiwyh] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the wygiwyh role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE wygiwyh PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /usr/src/app
    # WYGIWYH's own start: migrations, the first account, then the web app and
    # the task worker under its own supervisord, as the app user.
    export HOME=/tmp
    exec setpriv --reuid=app --regid=app --init-groups /start-single
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
