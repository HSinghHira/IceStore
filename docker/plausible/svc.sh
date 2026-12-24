#!/bin/bash
# Starts one Plausible Analytics service for supervisord. Usage: plausible-svc <name>
set -euo pipefail
svc=${1:?usage: plausible-svc <name>}

PGBIN=/usr/libexec/postgresql16
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

wait_db() {
  deadline=$((SECONDS + 600))
  until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for PostgreSQL"; exit 1; }
    sleep 2
  done
  # keep the plausible role's password the same as $DATA/secrets.env
  as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 -c "ALTER ROLE plausible PASSWORD '${DB_PASSWORD}';" >/dev/null
}

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" -D /var/lib/plausible/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    wait_db
    cd /app
    deadline=$((SECONDS + 600))
    until curl -fsS -o /dev/null http://127.0.0.1:8123/ping; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for ClickHouse"; exit 1; }
      sleep 2
    done
    setpriv --reuid=999 --regid=65534 --clear-groups /entrypoint.sh db createdb
    setpriv --reuid=999 --regid=65534 --clear-groups /entrypoint.sh db migrate
    exec setpriv --reuid=999 --regid=65534 --clear-groups /entrypoint.sh run
    ;;
  clickhouse)
    cd /app
    CLICKHOUSE_WATCHDOG_ENABLE=0 exec setpriv --reuid=clickhouse --regid=clickhouse --init-groups /opt/clickhouse/lib/ld-2.*.so --library-path /opt/clickhouse/lib /usr/bin/clickhouse server --config-file=/etc/clickhouse-server/config.xml
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
