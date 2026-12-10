#!/bin/bash
# Starts one Libredesk service for supervisord. Usage: libredesk-svc <name>
set -euo pipefail
svc=${1:?usage: libredesk-svc <name>}

PGBIN=/usr/libexec/postgresql17
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
psql_ld() { as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 "$@"; }

case $svc in
  postgres)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups redis-server \
      --bind 127.0.0.1 --port 6379 --dir /data/redis --appendonly yes \
      --save 60 100 --protected-mode yes
    ;;
  libredesk)
    deadline=$((SECONDS + 600))
    until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432 && redis-cli -h 127.0.0.1 ping >/dev/null 2>&1; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[libredesk] gave up waiting for PostgreSQL and Redis"; exit 1; }
      sleep 2
    done
    # Keep the libredesk role's password the same as /data/secrets.env.
    psql_ld -c "ALTER ROLE libredesk PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /libredesk
    # Upstream's own steps: install the tables once (with the System user),
    # run any migrations, then the server.
    ./libredesk --install --idempotent-install --yes --config /libredesk/config.toml
    ./libredesk --upgrade --yes --config /libredesk/config.toml
    # Libredesk keeps its root URL (links in emails and the chat widget) in
    # the database, which wins over env vars: copy PUBLIC_URL in on every
    # start once it is a real address.
    if [ -n "${ICESTORE_ROOT_URL:-}" ]; then
      psql_ld -d libredesk -c "UPDATE settings SET value = to_jsonb('${ICESTORE_ROOT_URL}'::text) WHERE key = 'app.root_url';" >/dev/null
    fi
    exec ./libredesk --config /libredesk/config.toml
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
