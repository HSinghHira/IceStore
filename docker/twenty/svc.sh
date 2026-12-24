#!/bin/bash
# Starts one Twenty service for supervisord. Usage: twenty-svc <name>
set -euo pipefail
svc=${1:?usage: twenty-svc <name>}

PGBIN=/usr/libexec/postgresql17

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[twenty] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the twenty role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE twenty PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app/packages/twenty-server
    exec setpriv --reuid=1000 --regid=1000 --clear-groups /app/entrypoint.sh node dist/main
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups /usr/bin/redis-server --bind 127.0.0.1 --port 6379 \
      --dir /data/redis --appendonly yes --protected-mode yes
    ;;
  worker)
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do sleep 3; done
    cd /app/packages/twenty-server
    sleep 60
    exec setpriv --reuid=1000 --regid=1000 --clear-groups env DISABLE_DB_MIGRATIONS=true DISABLE_CRON_JOBS_REGISTRATION=true yarn worker:prod
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
