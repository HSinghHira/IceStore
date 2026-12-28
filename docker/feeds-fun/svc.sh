#!/bin/bash
# Starts one Feeds Fun service for supervisord. Usage: feeds-fun-svc <name>
set -euo pipefail
svc=${1:?usage: feeds-fun-svc <name>}

PGBIN=/usr/lib/postgresql/17/bin

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  workers)
    until curl -fsS -o /dev/null -X POST http://127.0.0.1:8000/spa/test/ok; do sleep 3; done
    cd /ffun
    exec setpriv --reuid=0 --regid=0 --init-groups ffun workers --loader --librarian
    ;;
  web)
    until curl -fsS -o /dev/null -X POST http://127.0.0.1:8000/spa/test/ok; do sleep 3; done
    cd /ffun
    exec setpriv --reuid=0 --regid=0 --init-groups nginx -c /etc/nginx/feeds-fun.conf -g 'daemon off;'
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[feeds-fun] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE ffun PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /ffun
    chown 0:0 "/proc/$$/fd/1" "/proc/$$/fd/2" || true
    exec setpriv --reuid=0 --regid=0 --init-groups sh -c 'ffun migrate && exec uvicorn ffun.application.application:app --host 127.0.0.1 --port 8000 --workers 1'
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
