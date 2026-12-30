#!/bin/bash
# Starts one HyperBot service for supervisord. Usage: hyperbot-svc <db|redis|web|bot>
set -euo pipefail
svc=${1:?usage: hyperbot-svc <db|redis|web|bot>}
PGBIN=/usr/lib/postgresql/17/bin
as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
as_app() { setpriv --reuid=appuser --regid=appuser --init-groups "$@"; }

wait_for() {
  local what=$1 deadline=$((SECONDS + 600))
  shift
  until "$@" >/dev/null 2>&1; do
    [ "$SECONDS" -lt "$deadline" ] || { echo "[$svc] gave up waiting for $what"; exit 1; }
    sleep 2
  done
}

# Imported plugins live in their own folder, but the npm packages they asked
# for are in the image and go away when it is updated. Put back missing ones.
restore_plugin_packages() {
  local missing=()
  mapfile -t missing < <(node -e '
    const fs = require("fs"), path = require("path"), dir = process.env.CUSTOM_PLUGIN_DIRECTORY;
    const wanted = new Set();
    for (const name of fs.existsSync(dir) ? fs.readdirSync(dir) : []) {
      try {
        const m = JSON.parse(fs.readFileSync(path.join(dir, name, "Plugin.json"), "utf8"));
        for (const p of m.NpmDependencies ?? []) wanted.add(p);
      } catch {}
    }
    for (const p of wanted) {
      const pkg = p.match(/^(@[^/]+\/[^@]+|[^@]+)/)?.[0];
      if (pkg && !p.startsWith("-") && !fs.existsSync(path.join("node_modules", pkg))) console.log(p);
    }')
  [ "${#missing[@]}" -gt 0 ] || return 0
  echo "[web] installing packages for your plugins: ${missing[*]}"
  as_app npm install --save --no-audit --no-fund --loglevel=error -- "${missing[@]}" \
    || echo "[web] could not install them; the plugins that need them will not load"
}

# The first admin, only while there are no users. The hash matches
# HashPassword in upstream's src/Web/Password.ts.
make_first_admin() {
  local salt hash
  salt=$(openssl rand -hex 32)
  hash=$(SALT=$salt node -e '
    process.stdout.write(require("crypto").pbkdf2Sync(process.env.ADMIN_PASSWORD, process.env.SALT, 210000, 64, "sha512").toString("hex"))')
  as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -d hyperbot -q -v ON_ERROR_STOP=1 \
    -v id="icestore$(openssl rand -hex 8)" -v name="$ADMIN_USERNAME" -v discord="$ADMIN_DISCORD_ID" \
    -v hash="$hash" -v salt="$salt" <<'SQL'
INSERT INTO "DashboardUser" ("Id", "DiscordId", "Username", "DisplayName", "PasswordHash", "PasswordSalt", "Role", "UpdatedAt")
SELECT :'id', :'discord', :'name', :'name', :'hash', :'salt', 'SuperAdmin', now()
WHERE NOT EXISTS (SELECT 1 FROM "DashboardUser");
SQL
}

case $svc in
  db)
    exec setpriv --reuid=postgres --regid=postgres --init-groups "$PGBIN/postgres" \
      -D /data/postgres -c listen_addresses=127.0.0.1 -c port=5432 \
      -c unix_socket_directories=/run/postgresql
    ;;
  redis)
    exec setpriv --reuid=redis --regid=redis --init-groups \
      redis-server --bind 127.0.0.1 --port 6379 --dir /data/redis --save 300 10
    ;;
  web)
    cd /Application
    wait_for PostgreSQL as_pg "$PGBIN/pg_isready" -q -h 127.0.0.1 -p 5432
    wait_for Redis redis-cli -h 127.0.0.1 -p 6379 ping
    restore_plugin_packages
    as_app node_modules/.bin/prisma db push --skip-generate
    make_first_admin
    exec setpriv --reuid=appuser --regid=appuser --init-groups \
      env -u ADMIN_PASSWORD -u DB_PASSWORD node_modules/.bin/next start -H 0.0.0.0 -p 3000
    ;;
  bot)
    cd /Application
    wait_for "the dashboard" curl -fsS -m 5 http://127.0.0.1:3000/api/auth/status
    exec setpriv --reuid=appuser --regid=appuser --init-groups \
      env -u ADMIN_PASSWORD -u DB_PASSWORD node_modules/.bin/tsx dist/src/Bot/Main.js
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
