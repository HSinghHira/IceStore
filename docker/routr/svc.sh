#!/bin/bash
# Starts one Routr service for supervisord. Usage: routr-svc <name>
set -euo pipefail
svc=${1:?usage: routr-svc <name>}

PGBIN=/usr/libexec/postgresql16

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  routr)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[routr] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE routr PASSWORD '${DB_PASSWORD}';" >/dev/null
    echo "[routr] running the database migrations"
    cd /opt/routr-db
    setpriv --reuid=routr --regid=routr --init-groups env HOME=/tmp \
      node /usr/local/bin/prisma migrate deploy --schema /opt/routr-db/schema.prisma
    cd /opt/routr
    [ -f /data/certs/server.crt ] && [ -f /data/certs/server.key ] || \
      setpriv --reuid=routr --regid=routr --init-groups ./generate-certs.sh /data/certs
    chown routr:routr "/proc/$$/fd/1" "/proc/$$/fd/2" || true
    exec setpriv --reuid=routr --regid=routr --init-groups env CONFIG_PATH=/data/routr.yaml \
      PATH_TO_CERTS=/data/certs /opt/routr/routr-one
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
