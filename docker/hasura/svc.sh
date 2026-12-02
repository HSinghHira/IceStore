#!/bin/bash
# Starts one Hasura service for supervisord. Usage: hasura-svc <db|app>
set -euo pipefail
svc=${1:?usage: hasura-svc <db|app>}

case $svc in
  db)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "/usr/lib/postgresql/16/bin/postgres" \
      -D /icestore/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "/usr/lib/postgresql/16/bin/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /icestore/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "/usr/lib/postgresql/16/bin/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE hasura PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /

    # Upstream's own start command.
    exec graphql-engine serve
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
