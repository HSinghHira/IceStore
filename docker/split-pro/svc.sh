#!/bin/bash
# Starts one SplitPro service for supervisord. Usage: splitpro-svc <name>
set -euo pipefail
svc=${1:?usage: splitpro-svc <name>}

PGBIN=/usr/libexec/postgresql18
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql \
      -c shared_preload_libraries=pg_cron -c cron.database_name=splitpro \
      -c cron.use_background_workers=on -c "cron.timezone=${RECURRENCE_TIME_ZONE:-UTC}"
    ;;
  splitpro)
    deadline=$((SECONDS + 600))
    until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[splitpro] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the splitpro role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE splitpro PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    # Upstream's start script (reads *_FILE secrets, starts the server; the
    # server runs the migrations itself).
    exec setpriv --reuid=node --regid=node --init-groups /bin/sh /app/start.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
