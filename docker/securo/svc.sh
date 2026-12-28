#!/bin/bash
# Starts one Securo service for supervisord. Usage: securo-svc <name>
set -euo pipefail
svc=${1:?usage: securo-svc <name>}

PGBIN=/usr/lib/postgresql/17/bin

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  redis)
    mkdir -p /data/redis
    chown redis:redis /data/redis 2>/dev/null || true
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server --bind 127.0.0.1 --port 6379 \
      --dir /data/redis --appendonly yes --save "" --protected-mode yes
    ;;
  worker)
    until curl -fsS -o /dev/null http://127.0.0.1:8000/api/health; do sleep 3; done
    cd /app
    exec setpriv --reuid=0 --regid=0 --init-groups celery -A app.worker worker --loglevel=info --concurrency=2
    ;;
  beat)
    until curl -fsS -o /dev/null http://127.0.0.1:8000/api/health; do sleep 3; done
    cd /app
    exec setpriv --reuid=0 --regid=0 --init-groups celery -A app.worker beat --loglevel=info --schedule /data/celerybeat-schedule
    ;;
  web)
    until curl -fsS -o /dev/null http://127.0.0.1:8000/api/health; do sleep 3; done
    cd /app
    exec setpriv --reuid=0 --regid=0 --init-groups nginx -c /etc/nginx/securo.conf -g 'daemon off;'
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[securo] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE securo PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    chown 0:0 "/proc/$$/fd/1" "/proc/$$/fd/2" || true
    exec setpriv --reuid=0 --regid=0 --init-groups sh -c "alembic upgrade head && exec uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers ${WEB_CONCURRENCY:-1}"
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
