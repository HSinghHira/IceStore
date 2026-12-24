#!/bin/bash
# Starts one Fider service for supervisord. Usage: fider-svc <name>
set -euo pipefail
svc=${1:?usage: fider-svc <name>}

PGBIN=/usr/lib/postgresql/17/bin

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  mailpit)
    # Only the built-in fallback; with your own SMTP server it idles.
    exec /usr/local/bin/mailpit --listen 0.0.0.0:8025 --smtp 127.0.0.1:1025 \
      --database /data/mailpit/mailpit.db --max 500
    ;;
  fider)
    deadline=$((SECONDS + 600))
    until setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[fider] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the fider role's password the same as /data/secrets.env.
    setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/psql" -h /run/postgresql -U postgres \
      -q -v ON_ERROR_STOP=1 -c "ALTER ROLE fider PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    # Upstream's command: migrations, then the server on 3000.
    ./fider migrate
    exec ./fider
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
