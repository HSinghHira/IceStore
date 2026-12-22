#!/bin/bash
# Starts one GPT to PDF service for supervisord. Usage: gpt-to-pdf-svc <name>
set -euo pipefail
svc=${1:?usage: gpt-to-pdf-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

PGBIN=/usr/lib/postgresql/17/bin
SQL_DIR=/opt/gpt-to-pdf/sql
AS_NODE=(setpriv --reuid=node --regid=node --init-groups)

# wait_for <what> <test command...>: up to 15 minutes, then supervisord restarts us
wait_for() {
  local what=$1 deadline=$((SECONDS + 900)); shift
  until "$@" >/dev/null 2>&1; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for $what"; exit 1; }
    sleep 2
  done
}
pg_up() { "$PGBIN/pg_isready" -h 127.0.0.1 -p 5432 -q; }
web_up() { curl -fsS -o /dev/null -m 5 http://127.0.0.1:3000/api/health; }
db_psql() { PGOPTIONS="-c client_min_messages=warning" psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -q "$@"; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" -D /data/postgres \
      -c listen_addresses=127.0.0.1 -c unix_socket_directories=/run/postgresql
    ;;
  web)
    wait_for PostgreSQL pg_up
    # The tables: Prisma's schema once, then upstream's SQL files and the
    # IceStore fix on every start (they only add what is missing).
    if [ "$(db_psql -tA -c "SELECT to_regclass('public.\"ExportEvent\"') IS NOT NULL")" != t ]; then
      echo "first start: creating the tables"
      db_psql -f "$SQL_DIR/000_schema.sql"
    fi
    for f in "$SQL_DIR"/0[0-9][1-9]_*.sql "$SQL_DIR"/900_icestore.sql; do
      db_psql -f "$f"
    done
    cd /app/apps/web
    export HOSTNAME=127.0.0.1 PORT=3000
    exec "${AS_NODE[@]}" node server.js
    ;;
  gateway)
    wait_for "the web server" web_up
    exec nginx -c /etc/nginx/icestore.conf -g 'daemon off;'
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
