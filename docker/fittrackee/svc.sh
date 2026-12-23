#!/bin/bash
# Starts one FitTrackee service for supervisord. Usage: fittrackee-svc <name>
set -euo pipefail
svc=${1:?usage: fittrackee-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

PGBIN=/usr/libexec/postgresql18
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
as_ft() { setpriv --reuid=fittrackee --regid=fittrackee --init-groups "$@"; }
pg_up() { as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  fittrackee)
    deadline=$((SECONDS + 600))
    until pg_up; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE fittrackee PASSWORD '${DB_PASS}';" >/dev/null
    cd /usr/src/app
    # The first account, once: after the tables exist, as an owner.
    if [ ! -e /data/.admin_created ]; then
      as_ft ftcli db upgrade
      if as_ft ftcli users create admin --email "$ADMIN_EMAIL" --password "$ADMIN_PASSWORD" --role owner ${TZ:+--tz "$TZ"} 2>&1 \
          | tee /dev/stderr | grep -q "created"; then
        touch /data/.admin_created
      fi
    fi
    # Upstream's start script: database upgrade, then gunicorn on 5000.
    exec setpriv --reuid=fittrackee --regid=fittrackee --init-groups sh docker-entrypoint.sh
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
