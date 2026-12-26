#!/bin/bash
# Starts one Documize service for supervisord. Usage: documize-svc <name>
set -euo pipefail
PGBIN=/usr/lib/postgresql/17/bin
case ${1:?} in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql ;;
  documize)
    deadline=$((SECONDS + 300))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[documize] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    cd /data
    exec setpriv --reuid=documize --regid=documize --init-groups /usr/local/bin/documize ;;
  *) echo "unknown service $1"; exit 1 ;;
esac
