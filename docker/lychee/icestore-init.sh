#!/bin/bash
# IceStore start script for Lychee. Upstream's entrypoint.sh runs next: it
# checks the settings, runs the migrations and starts Octane as www-data.
#
#   - APP_KEY (base64, 32 bytes) is made on the first start and kept in
#     /data/icestore/secrets.env, unless it is set in the app settings.
#   - One container: SQLite in /data/lychee.sqlite, QUEUE_CONNECTION=sync.
#   - Photo links use /uploads, so they work from any address; APP_URL
#     still holding [ZIMAOS-IP-ADDRESS] is dropped.
#   - First start: once Lychee answers, the user admin is made with
#     LYCHEE_ADMIN_PASSWORD or a made password (the first user is admin).
#   - Every blank variable is dropped, so the default is used.
set -euo pipefail

DATA=${ICESTORE_DATA:-/data/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(compgen -e); do
  [ -z "${!v}" ] && unset "$v"
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
if ! grep -q '^APP_KEY=' "$SECRETS"; then
  printf 'APP_KEY=base64:%s\n' "$(head -c 32 /dev/urandom | base64 | tr -d '\n')" >> "$SECRETS"
fi
ensure_secret ADMIN_PASSWORD 12
APP_KEY=${APP_KEY:-$(secret APP_KEY)}
PASSWORD_SET=
if [ -n "${LYCHEE_ADMIN_PASSWORD:-}" ]; then PASSWORD_SET=1; pass=$LYCHEE_ADMIN_PASSWORD; else pass=$(secret ADMIN_PASSWORD); fi
unset LYCHEE_ADMIN_PASSWORD
user=${LYCHEE_ADMIN_USER:-admin}
[ -n "$APP_KEY" ] && [ -n "$pass" ] || { log "could not make the secrets"; exit 1; }

case ${APP_URL:-} in
  *ZIMAOS-IP-ADDRESS*)
    log "APP_URL still has [ZIMAOS-IP-ADDRESS]; using the default. Set it to http://<your ZimaOS IP>:7219 for correct share links."
    unset APP_URL ;;
esac
export APP_KEY
export DB_CONNECTION=${DB_CONNECTION:-sqlite}
export DB_DATABASE=${DB_DATABASE:-/data/lychee.sqlite}
export QUEUE_CONNECTION=${QUEUE_CONNECTION:-sync}
export LYCHEE_UPLOADS_URL=${LYCHEE_UPLOADS_URL:-/uploads}
export APP_TIMEZONE=${APP_TIMEZONE:-${TZ:-UTC}}

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: key_len=${#APP_KEY} db=$DB_CONNECTION:$DB_DATABASE user=$user pass_len=${#pass} url=${APP_URL:-<default>}"
  exit 0
fi

if [ "$DB_CONNECTION" = sqlite ]; then
  mkdir -p "$(dirname "$DB_DATABASE")"
  [ -f "$DB_DATABASE" ] || touch "$DB_DATABASE"
  chown www-data:www-data "$DB_DATABASE" "$(dirname "$DB_DATABASE")"
fi
mkdir -p /app/public/uploads /app/storage/logs /app/storage/tmp
chown www-data:www-data /app/public/uploads /app/storage/logs /app/storage/tmp

if [ ! -f "$DATA/admin-made" ]; then
  (
    for _ in $(seq 1 180); do
      curl -fsS -o /dev/null http://127.0.0.1:8000/up 2>/dev/null && break
      sleep 2
    done
    cd /app
    if gosu www-data php artisan lychee:create_user "$user" "$pass"; then
      touch "$DATA/admin-made"
    else
      log "could not make the user $user (one may exist already); touch data/icestore/admin-made to stop trying"
    fi
  ) &
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7219"
cred_add USER "$user"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in LYCHEE_ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$pass"
  cred_note "Also saved in /DATA/AppData/lychee/data/icestore/secrets.env"
fi
cred_note "Made on the first start. Change the password in Lychee's settings."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8000/up" &

exec "$@"
