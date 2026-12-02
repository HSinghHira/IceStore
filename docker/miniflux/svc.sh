#!/bin/bash
# Starts one Miniflux service for supervisord. Usage: miniflux-svc <name>
set -euo pipefail
svc=${1:?usage: miniflux-svc <name>}

PGBIN=/usr/libexec/postgresql17

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses='' -c unix_socket_directories=/run/postgresql
    ;;
  miniflux)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h /run/postgresql; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[miniflux] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Upstream runs as nobody (65534); migrations and the first admin, then the server.
    exec setpriv --reuid=65534 --regid=65534 --clear-groups /usr/bin/miniflux
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
