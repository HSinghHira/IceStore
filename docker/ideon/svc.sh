#!/bin/bash
# Starts one Ideon service for supervisord. Usage: ideon-svc <db|app>
set -euo pipefail
svc=${1:?usage: ideon-svc <db|app>}
PGBIN=/usr/lib/postgresql/17/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }

case $svc in
  db)
    mkdir -p /run/postgresql && chown postgres:postgres /run/postgresql
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  app)
    deadline=$((SECONDS + 600))
    until as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432; do
      [ "$SECONDS" -lt "$deadline" ] || { echo "[app] gave up waiting for PostgreSQL"; exit 1; }
      sleep 2
    done
    # Keep the role's password the same as /data/secrets.env.
    as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -q -v ON_ERROR_STOP=1 \
      -c "ALTER ROLE ideon PASSWORD '${DB_PASSWORD}';" >/dev/null
    cd /app
    if [ -n "${ICESTORE_NEEDS_URL:-}" ]; then
      # APP_URL is not set yet: show what to do instead of redirecting
      # browsers to localhost.
      exec setpriv --reuid=appuser --regid=appuser --init-groups node -e '
        const msg = "<!doctype html><meta charset=utf-8><title>Ideon: one more step</title>" +
          "<body style=\"font-family:sans-serif;max-width:40em;margin:4em auto;line-height:1.5\">" +
          "<h1>Ideon needs its address</h1><p>Ideon sends every page to the address in <b>APP_URL</b>, " +
          "which still holds the placeholder.</p><ol><li>Open the app settings in ZimaOS.</li>" +
          "<li>Set <b>APP_URL</b> to <code>http://&lt;your ZimaOS IP&gt;:7948</code>, the address you opened this page at.</li>" +
          "<li>Save. The app restarts and Ideon opens here.</li></ol></body>";
        require("http").createServer((q, r) => {
          if (q.url === "/api/health") { r.end("ok"); return; }
          r.writeHead(503, {"Content-Type": "text/html; charset=utf-8"}); r.end(msg);
        }).listen(3000, "0.0.0.0");'
    fi
    # Upstream's entrypoint: folders, ownership (PUID/PGID), then the
    # server as appuser.
    exec /app/docker-entrypoint.sh node dist/server.cjs
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
