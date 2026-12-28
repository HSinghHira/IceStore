#!/bin/bash
# Starts one Meme Search service for supervisord. Usage: meme-search-svc <name>
set -euo pipefail
svc=${1:?usage: meme-search-svc <name>}

PGBIN=/usr/lib/postgresql/17/bin

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  jobs)
    until curl -fsS -o /dev/null http://127.0.0.1:3000/up; do sleep 3; done
    cd /rails
    exec setpriv --reuid=rails --regid=rails --init-groups /rails/bin/docker-entrypoint ./bin/jobs
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[meme-search] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE meme_search PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /rails
    chown rails:rails "/proc/$$/fd/1" "/proc/$$/fd/2" || true
    exec setpriv --reuid=rails --regid=rails --init-groups /rails/bin/docker-entrypoint ./bin/rails server -b 0.0.0.0
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
