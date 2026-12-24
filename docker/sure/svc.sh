#!/bin/bash
# Starts one Sure service for supervisord. Usage: sure-svc <name>
set -euo pipefail
svc=${1:?usage: sure-svc <name>}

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
      [ "$SECONDS" -lt "$deadline" ] || { echo "[sure] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the sure role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE sure PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /rails
    exec setpriv --reuid=1000 --regid=1000 --clear-groups /rails/bin/docker-entrypoint ./bin/rails server -b 0.0.0.0 -p 3000
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups /usr/bin/redis-server --bind 127.0.0.1 --port 6379 \
      --dir /data/redis --appendonly yes --protected-mode yes
    ;;
  worker)
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do sleep 3; done
    cd /rails
    exec setpriv --reuid=1000 --regid=1000 --clear-groups bundle exec sidekiq
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
