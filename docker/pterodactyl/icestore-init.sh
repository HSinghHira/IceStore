#!/bin/bash
# IceStore start script for Pterodactyl Panel. Runs as root, once per start:
#
#   - /data/var/.env: APP_KEY and HASHIDS_SALT, in the file upstream's
#     entrypoint would make (made here first so the migrations can run),
#     plus the database and Redis settings, so artisan in `docker exec`
#     works too.
#   - /data/secrets.env: the database password, made on first start.
#   - APP_URL comes from PUBLIC_URL (Wings nodes and links use it). While it
#     still has [ZIMAOS-IP-ADDRESS], localhost is used and the log says what
#     to do.
#   - MariaDB (/data/mysql) and Redis (/data/redis) start in the background,
#     the migrations run, and on first start an admin account is made with a
#     password saved in /data/.admin_password. supervisord takes the two
#     databases over (svc.sh).
#   - the panel's logs and extensions (the folders upstream's compose file
#     mounts) live in /data/logs, /data/extensions and
#     /data/extension-assets.
#   - every other blank variable is dropped, so the panel uses its default.
#
# Then upstream's entrypoint runs, and the handoff at the end of svc.sh
# starts supervisord.
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PASS_FILE=$DATA/.admin_password
PORT=7489
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/var" "$DATA/mysql" "$DATA/redis" /run/mysqld
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 24
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD DB_CONNECTION=mysql DB_HOST=127.0.0.1 DB_PORT=3306 DB_DATABASE=panel DB_USERNAME=pterodactyl
export REDIS_HOST=127.0.0.1 REDIS_PORT=6379 CACHE_DRIVER=redis SESSION_DRIVER=redis QUEUE_CONNECTION=redis
export CACHE_STORE=redis APP_ENV=production
[ -n "${QUEUE_WORKER_ENABLED:-}" ] || export QUEUE_WORKER_ENABLED=true
[ -n "${SCHEDULER_ENABLED:-}" ] || export SCHEDULER_ENABLED=true
[ -n "${LARAVEL_OPTIMIZE:-}" ] || export LARAVEL_OPTIMIZE=true

# The env file upstream's entrypoint makes, made here so artisan can run now.
if [ ! -s "$DATA/var/.env" ]; then
  printf 'APP_KEY="base64:%s"\nHASHIDS_SALT="%s"\n' "$(openssl rand -base64 32)" "$(openssl rand -hex 32)" > "$DATA/var/.env"
fi
# The settings below also go in the env file, so `docker exec pterodactyl
# php artisan ...` (Pterodactyl's own p: commands) reaches the same database.
sed -i '/^# icestore-managed/,$d' "$DATA/var/.env"
{
  echo "# icestore-managed: rewritten on every start"
  for v in DB_CONNECTION DB_HOST DB_PORT DB_DATABASE DB_USERNAME DB_PASSWORD \
           REDIS_HOST REDIS_PORT CACHE_DRIVER CACHE_STORE SESSION_DRIVER QUEUE_CONNECTION APP_ENV; do
    printf '%s="%s"\n' "$v" "${!v}"
  done
} >> "$DATA/var/.env"
umask 022

PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:$PORT}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. Wings nodes need it to reach the panel."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
export APP_URL=${PUBLIC_URL%/}

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# The folders upstream's compose file mounts, kept in /data.
link_dir() {  # link_dir <app path> <data folder>
  mkdir -p "$2"
  if [ ! -L "$1" ]; then
    if [ -d "$1" ] && [ -z "$(ls -A "$2")" ]; then cp -a "$1/." "$2/"; fi
    rm -rf "$1"
    ln -s "$2" "$1"
  fi
  chown -R nginx:nginx "$2"
}
link_dir /app/var "$DATA/var"
link_dir /app/storage/logs "$DATA/logs"
link_dir /app/extensions "$DATA/extensions"
link_dir /app/public/assets/extensions "$DATA/extension-assets"
chown -R mysql:mysql "$DATA/mysql" /run/mysqld
chown -R redis:redis "$DATA/redis"
ln -sfn /app/var/.env /app/.env

# ---- MariaDB and Redis, in the background until supervisord takes over ----
NEW_DB=
if [ ! -d "$DATA/mysql/mysql" ]; then
  log "first start: creating the database"
  mariadb-install-db --user=mysql --datadir="$DATA/mysql" --skip-test-db >/dev/null
  NEW_DB=1
fi
su-exec mysql mariadbd --no-defaults --datadir="$DATA/mysql" --socket=/run/mysqld/mysqld.sock \
  --bind-address=127.0.0.1 --port=3306 --skip-name-resolve >/dev/null 2>&1 &
su-exec redis redis-server --bind 127.0.0.1 --port 6379 --dir "$DATA/redis" --appendonly yes --save "" --daemonize yes >/dev/null
for _ in $(seq 120); do
  mariadb-admin --socket=/run/mysqld/mysqld.sock ping >/dev/null 2>&1 && break
  sleep 1
done
mariadb --socket=/run/mysqld/mysqld.sock -u root <<SQL
CREATE DATABASE IF NOT EXISTS panel;
CREATE USER IF NOT EXISTS 'pterodactyl'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
ALTER USER 'pterodactyl'@'127.0.0.1' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON panel.* TO 'pterodactyl'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL

cd /app
log "running database migrations"
su-exec nginx php artisan migrate --force --seed --no-interaction >/dev/null

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
if [ -n "$NEW_DB" ] || [ ! -s "$PASS_FILE" ]; then
  if ! su-exec nginx php artisan tinker --execute='echo \Pterodactyl\Models\User::where("root_admin",true)->exists() ? "yes" : "no";' 2>/dev/null | grep -q yes; then
    umask 077
    openssl rand -hex 12 > "$PASS_FILE"
    umask 022
    su-exec nginx php artisan p:user:make --email=admin@example.com --username=admin \
      --name-first=Admin --name-last=User --password="$(cat "$PASS_FILE")" --admin=1 --no-interaction >/dev/null
    log "first start: made the admin account"
  fi
fi
cred_add USERNAME admin
if [ -s "$PASS_FILE" ]; then
  cred_add PASSWORD "$(cat "$PASS_FILE")"
  cred_note "Also saved in /DATA/AppData/pterodactyl/data/.admin_password. Change it under Account after signing in."
fi

# Upstream's entrypoint prepares nginx and the caches (its artisan calls
# need the databases), then runs the handoff (svc.sh handoff), which stops
# the two background databases and starts supervisord.
exec /bin/ash /app/.github/docker/entrypoint.sh /usr/local/bin/pterodactyl-svc handoff "$@"
