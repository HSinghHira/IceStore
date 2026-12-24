#!/bin/sh
# IceStore start script for solidtime (runs as root, every start).
#
#   /data/secrets.env   DB_PASSWORD, APP_KEY and the admin password
#   /data/passport/     the OAuth (Passport) key pair
#   /data/postgres/     PostgreSQL 15 data folder
#   /data/storage/      Laravel's storage folder (uploads, logs, caches)
#
# Blank settings from the app (ZimaOS passes them as empty strings) are
# dropped, so they mean "use solidtime's default".
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

DATA=${ICESTORE_DATA:-/data}
PG=$DATA/postgres
PGBIN=${ICESTORE_PGBIN:-/usr/lib/postgresql/15/bin}
SECRETS=$DATA/secrets.env
RUN_AS=${ICESTORE_RUN_AS:-laravel}

for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do unset "$v"; done

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7616}
PUBLIC_URL=${PUBLIC_URL%/}
ADMIN_EMAIL=$(printf '%s' "${ADMIN_EMAIL:-admin@example.com}" | tr 'A-Z' 'a-z')
ADMIN_NAME=${ADMIN_NAME:-Admin}

mkdir -p "$DATA/passport" "$PG" "$DATA/storage"
umask 077
touch "$SECRETS"
ensure_secret DB_PASSWORD 16
ensure_b64 APP_KEY_RAW 32
if [ ! -s "$DATA/passport/oauth-private.key" ]; then
  log "first start: making the Passport key pair"
  openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 -out "$DATA/passport/oauth-private.key" 2>/dev/null
  openssl pkey -in "$DATA/passport/oauth-private.key" -pubout -out "$DATA/passport/oauth-public.key"
fi
umask 022
DB_PASSWORD=$(secret DB_PASSWORD)
[ -n "$DB_PASSWORD" ] && [ -n "$(secret APP_KEY_RAW)" ] || { log "could not make the secrets (openssl)"; exit 1; }

# Laravel's storage folder lives in /data; fill it from the image once.
if [ ! -d "$DATA/storage/framework" ]; then
  cp -a /opt/storage-skel/. "$DATA/storage/" 2>/dev/null || true
fi
mkdir -p "$DATA/storage/framework/cache" "$DATA/storage/framework/sessions" \
  "$DATA/storage/framework/views" "$DATA/storage/logs" "$DATA/storage/app/public"

export APP_NAME=${APP_NAME:-solidtime}
export APP_ENV=production APP_DEBUG=${APP_DEBUG:-false}
export APP_URL=$PUBLIC_URL
export APP_KEY=${APP_KEY:-base64:$(secret APP_KEY_RAW)}
export APP_FORCE_HTTPS=${APP_FORCE_HTTPS:-false}
export TRUSTED_PROXIES=${TRUSTED_PROXIES:-0.0.0.0/0,2000:0:0:0:0:0:0:0/3}
export PASSPORT_PRIVATE_KEY="$(cat "$DATA/passport/oauth-private.key")"
export PASSPORT_PUBLIC_KEY="$(cat "$DATA/passport/oauth-public.key")"
export SUPER_ADMINS=${SUPER_ADMINS:-$ADMIN_EMAIL}
export LOG_CHANNEL=${LOG_CHANNEL:-stderr} LOG_LEVEL=${LOG_LEVEL:-warning}
export DB_CONNECTION=pgsql DB_HOST=127.0.0.1 DB_PORT=5432 DB_SSL_MODE=disable
export DB_DATABASE=solidtime DB_USERNAME=solidtime DB_PASSWORD
export QUEUE_CONNECTION=${QUEUE_CONNECTION:-database}
export FILESYSTEM_DISK=${FILESYSTEM_DISK:-local} PUBLIC_FILESYSTEM_DISK=${PUBLIC_FILESYSTEM_DISK:-public}
# Mail goes to the log until an SMTP server is set.
if [ -n "${MAIL_HOST:-}" ]; then export MAIL_MAILER=${MAIL_MAILER:-smtp}; else export MAIL_MAILER=${MAIL_MAILER:-log}; fi
export MAIL_FROM_ADDRESS=${MAIL_FROM_ADDRESS:-no-reply@solidtime.local}
export MAIL_FROM_NAME=${MAIL_FROM_NAME:-solidtime}
export APP_ENABLE_REGISTRATION=${APP_ENABLE_REGISTRATION:-off}
export AUTO_DB_MIGRATE=false

[ -z "${ICESTORE_DRY_RUN:-}" ] || { log "dry run: APP_URL=$APP_URL admin=$ADMIN_EMAIL"; exit 0; }

mkdir -p /run/postgresql
chown postgres:postgres "$PG" /run/postgresql
chmod 700 "$PG"
chown -R laravel "$DATA/storage"
chown -R root:root "$DATA/passport"

as_pg() { setpriv --reuid=postgres --regid=postgres --init-groups "$@"; }
as_app() { setpriv --reuid=laravel --regid="$(id -g laravel)" --init-groups env HOME=/home/laravel "$@"; }

if [ ! -s "$PG/PG_VERSION" ]; then
  log "first start: creating the database"
  pw=$(mktemp); printf '%s' "$DB_PASSWORD" > "$pw"; chown postgres "$pw"
  as_pg "$PGBIN/initdb" -D "$PG" -U postgres -E UTF8 --locale=C.UTF-8 \
    --auth-local=trust --auth-host=scram-sha-256 --pwfile="$pw" >/dev/null
  rm -f "$pw"
fi
as_pg "$PGBIN/pg_ctl" -D "$PG" -w -t 120 -l "$PG/startup.log" \
  -o "-c listen_addresses=127.0.0.1 -c port=5432 -c unix_socket_directories=/run/postgresql" start >/dev/null
psql_pg() { as_pg "$PGBIN/psql" -h /run/postgresql -U postgres -v ON_ERROR_STOP=1 -qtA "$@"; }
if [ "$(psql_pg -c "SELECT 1 FROM pg_roles WHERE rolname='solidtime'")" != 1 ]; then
  psql_pg -c "CREATE ROLE solidtime LOGIN PASSWORD '$DB_PASSWORD'"
  psql_pg -c "CREATE DATABASE solidtime OWNER solidtime"
fi

cd /var/www/html
rc=0
{
  log "migrating the database"
  as_app php artisan migrate --force --no-interaction
  as_app php artisan storage:link --force >/dev/null 2>&1 || true
  as_app php artisan optimize:clear >/dev/null
  as_app php artisan optimize >/dev/null
  if ! grep -q '^ADMIN_PASSWORD=' "$SECRETS"; then
    log "first start: making the admin $ADMIN_EMAIL"
    out=$(as_app php artisan admin:user:create "$ADMIN_NAME" "$ADMIN_EMAIL" --verify-email --no-interaction 2>&1) || true
    pass=$(printf '%s\n' "$out" | sed -n 's/^Password: //p' | head -1)
    if [ -n "$pass" ]; then
      echo "ADMIN_PASSWORD=$pass" >> "$SECRETS"
    else
      printf '%s\n' "$out"
      log "could not make the admin (see above)"
    fi
  fi
} || rc=$?
as_pg "$PGBIN/pg_ctl" -D "$PG" -m fast -w stop >/dev/null || true
[ "$rc" = 0 ] || { log "setup failed"; exit "$rc"; }

cred_reset
cred_add "URL" "$(cred_url "$PUBLIC_URL")"
cred_add "EMAIL" "$ADMIN_EMAIL"
if [ -n "$(secret ADMIN_PASSWORD)" ]; then
  cred_add "PASSWORD" "$(secret ADMIN_PASSWORD)"
  cred_note "This is the first password. Change it in your profile after you sign in."
fi

log "starting PostgreSQL, solidtime, the scheduler and the queue worker"
exec supervisord -c /etc/icestore-supervisord.conf
