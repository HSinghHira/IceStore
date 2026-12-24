#!/bin/bash
# Starts one Immich service for supervisord. Usage: immich-svc <name>
set -euo pipefail
svc=${1:?usage: immich-svc <name>}

PGBIN=/usr/lib/postgresql/14/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

wait_db() {
  deadline=$((SECONDS + 600))
  until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for PostgreSQL"; exit 1; }
    sleep 2
  done
  # keep the immich role's password the same as $DATA/secrets.env
  as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 -c "ALTER ROLE immich PASSWORD '${DB_PASSWORD}';" >/dev/null
}

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" -D /icestore/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql -c shared_preload_libraries=vchord.so -c max_wal_size=2GB -c shared_buffers=512MB -c wal_compression=on
    ;;
  app)
    wait_db
    cd /usr/src/app
    # Immich creates its extensions (vchord, earthdistance, ...) itself, which needs a superuser.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 -c "ALTER ROLE immich SUPERUSER;" >/dev/null
    export IMMICH_HOST=0.0.0.0 IMMICH_PORT=2283
    exec start.sh
    ;;
  redis)
    cd /usr/src/app
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server --bind 127.0.0.1 --port 6379 --dir /icestore/redis --appendonly yes --protected-mode yes
    ;;
  ml)
    cd /usr/src/app
    if [ "${ICESTORE_DISABLE_ML:-false}" = true ]; then echo "[ml] off (ICESTORE_DISABLE_ML)"; exec sleep infinity; fi
    cd /usr/src
    export PATH=/opt/venv/bin:$PATH PYTHONPATH=/usr/src VIRTUAL_ENV=/opt/venv PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 MACHINE_LEARNING_MODEL_ARENA=false IMMICH_HOST=127.0.0.1 IMMICH_PORT=3003
    # About one start in five, the copied-in service hangs right after it
    # forks its worker and never answers. Give it 120 s to answer /ping;
    # if it does not, stop it so supervisord starts it again.
    /opt/venv/bin/python -m immich_ml &
    pid=$!
    for _ in $(seq 120); do
      if curl -fsS -m 3 -o /dev/null http://127.0.0.1:3003/ping; then wait "$pid"; exit $?; fi
      kill -0 "$pid" 2>/dev/null || { wait "$pid"; exit $?; }
      sleep 1
    done
    echo "[ml] no answer after 120 s, starting it again"
    pkill -TERM -P "$pid" 2>/dev/null; kill "$pid" 2>/dev/null; sleep 10
    pkill -KILL -f "gunicorn immich_ml" 2>/dev/null; kill -9 "$pid" 2>/dev/null
    exit 1
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
