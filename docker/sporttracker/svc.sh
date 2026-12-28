#!/bin/bash
# Starts one SportTracker service for supervisord. Usage: sporttracker-svc <name>
set -euo pipefail
svc=${1:?usage: sporttracker-svc <name>}

PGBIN=/usr/lib/postgresql/17/bin

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[sporttracker] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE sporttracker PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /opt/SportTracker/sporttracker
    chown sporttracker "/proc/$$/fd/1" "/proc/$$/fd/2"
    exec setpriv --reuid=sporttracker --regid=sporttracker --init-groups sporttracker-run
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
