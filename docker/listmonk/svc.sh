#!/bin/bash
# Starts one listmonk service for supervisord. Usage: listmonk-svc <name>
set -euo pipefail
svc=${1:?usage: listmonk-svc <name>}

PGBIN=/usr/libexec/postgresql17

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  listmonk)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[listmonk] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the listmonk role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE listmonk PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /listmonk
    # Upstream's own steps: install the tables once (with the Super Admin),
    # run any migrations, then the server. --config '' means env vars only.
    docker-entrypoint.sh ./listmonk --install --idempotent --yes --config ''
    docker-entrypoint.sh ./listmonk --upgrade --yes --config ''
    exec docker-entrypoint.sh ./listmonk --config ''
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
