#!/bin/bash
# Starts one EverShop service for supervisord. Usage: evershop-svc <name>
set -euo pipefail
svc=${1:?usage: evershop-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

PGBIN=/usr/libexec/postgresql16
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
pg_up() { as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  evershop)
    deadline=$((SECONDS + 600))
    until pg_up; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE evershop PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    # Upstream's command: sets up its tables on start, then serves on 3000.
    exec setpriv --reuid=node --regid=node --init-groups npm run start
    ;;
  admin)
    # The first admin, once, after EverShop answers (its tables exist then).
    [ ! -e /data/.admin_created ] || exit 0
    until curl -fsS -o /dev/null http://127.0.0.1:3000/; do sleep 5; done
    cd /app
    if setpriv --reuid=node --regid=node --init-groups npx evershop user:create \
        --name "$ADMIN_NAME" --email "$ADMIN_EMAIL" --password "$ADMIN_PASSWORD"; then
      touch /data/.admin_created
    fi
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
