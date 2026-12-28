#!/bin/bash
# Starts one SOLECTRUS service for supervisord. Usage: solectrus-svc <name>
set -euo pipefail
svc=${1:?usage: solectrus-svc <name>}

PGBIN=/usr/libexec/postgresql17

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
  influxdb)
    # Collectors write here from other containers, so it listens on every
    # address; the token from /data/secrets.env guards it.
    exec setpriv --reuid=app --regid=app --init-groups influxd --bolt-path /data/influxdb/influxd.bolt \
      --engine-path /data/influxdb/engine --http-bind-address :8086 --reporting-disabled
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[solectrus] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE solectrus PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    chown app:app "/proc/$$/fd/1" "/proc/$$/fd/2" || true
    exec setpriv --reuid=app --regid=app --init-groups docker/entrypoint.sh ./bin/rails server -b 0.0.0.0 -p 3000
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
