#!/bin/bash
# Starts one Kinto service for supervisord. Usage: kinto-svc <db|app>
set -euo pipefail
svc=${1:?usage: kinto-svc <db|app>}
PGBIN=/usr/lib/postgresql/15/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
as_app() { setpriv --reuid=app --regid=app --init-groups "$@"; }

case $svc in
  db)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE kinto PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    as_app kinto migrate --ini "$KINTO_INI"
    # The admin account, with the password from the CREDENTIALS banner.
    as_app kinto create-user --ini "$KINTO_INI" -u "$ADMIN_USER" -p "$ADMIN_PASSWORD" >/dev/null
    exec setpriv --reuid=app --regid=app --init-groups kinto start --ini "$KINTO_INI" --port 8888
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
