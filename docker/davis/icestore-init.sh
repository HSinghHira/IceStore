#!/bin/sh
# IceStore start script for Davis.
#
#   - APP_SECRET and ADMIN_PASSWORD made once and kept in
#     /data/icestore/secrets.env.
#   - SQLite database in /data unless DATABASE_URL is set.
#   - Runs the database migrations, then starts Caddy and PHP-FPM.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/data/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret APP_SECRET 16
ensure_secret ADMIN_PASSWORD 9
APP_SECRET=${APP_SECRET:-$(secret APP_SECRET)}
ADMIN_PASSWORD=${ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}
[ -n "$APP_SECRET" ] && [ -n "$ADMIN_PASSWORD" ] || { log "could not make the secrets"; exit 1; }
ADMIN_LOGIN=${ADMIN_LOGIN:-admin}
DATABASE_DRIVER=${DATABASE_DRIVER:-sqlite}
DATABASE_URL=${DATABASE_URL:-sqlite:////data/davis-database.db}
APP_TIMEZONE=${APP_TIMEZONE:-${TZ:-}}
export APP_SECRET ADMIN_PASSWORD ADMIN_LOGIN DATABASE_DRIVER DATABASE_URL APP_TIMEZONE

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: secret_len=${#APP_SECRET} admin=$ADMIN_LOGIN pass_len=${#ADMIN_PASSWORD} db=$DATABASE_URL"
  exit 0
fi

cd /var/www/davis
log "migrating the database"
php bin/console doctrine:migrations:migrate --no-interaction --allow-no-migration
php bin/console cache:clear --no-interaction >/dev/null 2>&1 || true
chown -R www-data:www-data /data /var/www/davis/var
chown root:root "$DATA" "$SECRETS"

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7242"
cred_add "Admin user" "$ADMIN_LOGIN"
cred_add "Admin password" "$ADMIN_PASSWORD"
cred_note "Sign in to the dashboard and make the users and calendars."
cred_note "CalDAV/CardDAV address for apps: http://[ZIMAOS-IP-ADDRESS]:7242/dav/"
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:9000/" &

exec "$@"
