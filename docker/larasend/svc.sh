#!/bin/bash
# Starts one Larasend service for supervisord. Usage: larasend-svc <name>
set -euo pipefail
svc=${1:?usage: larasend-svc <name>}

PGBIN=/usr/libexec/postgresql17

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  queue)
    until curl -fsS -o /dev/null http://127.0.0.1:8080/up; do sleep 3; done
    cd /var/www/html
    exec setpriv --reuid=0 --regid=0 --init-groups php artisan queue:work --queue=default,webhooks --tries=3 --timeout=150
    ;;
  scheduler)
    until curl -fsS -o /dev/null http://127.0.0.1:8080/up; do sleep 3; done
    cd /var/www/html
    exec setpriv --reuid=0 --regid=0 --init-groups php artisan schedule:work
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[larasend] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE larasend PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /var/www/html
    chown 0:0 "/proc/$$/fd/1" "/proc/$$/fd/2" || true
    exec setpriv --reuid=0 --regid=0 --init-groups larasend-entrypoint larasend-server
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
