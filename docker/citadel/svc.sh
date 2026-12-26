#!/bin/bash
# Starts one Citadel service for supervisord. Usage: citadel-svc <name>
set -euo pipefail
svc=${1:?usage: citadel-svc <name>}

# PostgreSQL 19 lives in /opt/pg with its own libraries (see the Dockerfile).
PGBIN=/opt/pg/usr/local/bin
PGLIB=/opt/pg/usr/local/lib:/opt/pg/usr/lib:/opt/pg/lib
pg() { LD_LIBRARY_PATH=$PGLIB setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

case $svc in
  postgres)
    export LD_LIBRARY_PATH=$PGLIB
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql -c shared_buffers=64MB
    ;;
  citadel)
    deadline=$((SECONDS + 600))
    until pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[citadel] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the citadel role's password the same as /data/secrets.env.
    pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE citadel PASSWORD '${PG_PASSWORD}';" >/dev/null
    # Upstream's entrypoint: joins the Docker socket's group, drops to its user.
    exec /usr/local/bin/citadel-entrypoint serve
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
