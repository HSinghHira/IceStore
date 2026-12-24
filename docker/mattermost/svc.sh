#!/bin/bash
# Starts one Mattermost service for supervisord. Usage: mattermost-svc <name>
set -euo pipefail
svc=${1:?usage: mattermost-svc <name>}

PGBIN=$(ls -d /usr/lib/postgresql/*/bin | sort -V | tail -1)

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[mattermost] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the mattermost role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE mattermost PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /mattermost
    exec setpriv --reuid=2000 --regid=2000 --clear-groups /mattermost/bin/mattermost
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
