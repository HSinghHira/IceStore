#!/bin/bash
# Starts one Ryot service for supervisord. Usage: ryot-svc <name>
set -euo pipefail
svc=${1:?usage: ryot-svc <name>}

PGBIN=/usr/lib/postgresql/15/bin

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses='' -c unix_socket_directories=/run/postgresql
    ;;
  ryot)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h /run/postgresql; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[ryot] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    cd /home/ryot
    # Upstream's own start: Caddy on 8000, the backend on 5000, the web app on 3000.
    exec setpriv --reuid=ryot --regid=ryot --init-groups env HOME=/home/ryot /usr/local/bin/run-container.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
