#!/bin/bash
# Starts one ChiefOnboarding service for supervisord.
# Usage: chiefonboarding-svc postgres|web|scheduler
# web and scheduler are upstream's own two programs (back/supervisord.conf).
set -euo pipefail
svc=${1:?usage: chiefonboarding-svc <name>}

PGBIN=$(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1)
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

wait_db() {
  deadline=$((SECONDS + 600))
  until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "[$svc] gave up waiting for PostgreSQL"; exit 1; }
    sleep 2
  done
}

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" -D /data/postgres \
      -c listen_addresses=127.0.0.1 -c port=5432 -c unix_socket_directories=/run/postgresql
    ;;
  web)
    wait_db
    # keep the role's password the same as /data/secrets.env
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE chiefonboarding PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    uv run python manage.py collectstatic --no-input >/dev/null
    uv run python manage.py createcachetable
    uv run python manage.py migrate --no-input
    touch /run/chiefonboarding-migrated
    exec uv run gunicorn --worker-tmp-dir /dev/shm --access-logfile '-' back.wsgi -b 0.0.0.0:8000
    ;;
  scheduler)
    wait_db
    # django-q needs its tables; wait for the web program's migrations.
    until [ -f /run/chiefonboarding-migrated ]; do sleep 3; done
    cd /app
    exec uv run python manage.py qcluster
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
