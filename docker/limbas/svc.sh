#!/bin/bash
# Starts one LIMBAS service for supervisord. Usage: limbas-svc <name>
set -euo pipefail
svc=${1:?usage: limbas-svc <name>}
exec > >(sed -u "s/^/[$svc] /") 2>&1

PGBIN=/usr/lib/postgresql/17/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
pg_up() { as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until pg_up; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE limbas PASSWORD '${LIMBAS_DB_PASSWORD}';" >/dev/null
    rm -f /var/run/apache2/apache2.pid
    # Upstream's entrypoint: writes the config and installs LIMBAS on the
    # first start, then runs Apache (which drops to www-data itself).
    # The install runs as root, so its files in /data are handed back to
    # www-data before Apache starts.
    exec docker-entrypoint.sh sh -c \
      'chown -R www-data:www-data /data/dependent /data/localassets; exec apache2-foreground'

    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
