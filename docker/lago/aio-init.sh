#!/bin/bash
# Lago all-in-one: makes secrets, writes each service's environment,
# prepares the database, then hands over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
GATEWAY_PORT=8080

. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# Blank settings (ZimaOS passes them as empty strings) keep the defaults.
for name in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7826}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/storage"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret SECRET_KEY_BASE 64
ensure_secret LAGO_ENCRYPTION_PRIMARY_KEY 32
ensure_secret LAGO_ENCRYPTION_DETERMINISTIC_KEY 32
ensure_secret LAGO_ENCRYPTION_KEY_DERIVATION_SALT 32
DB_PASSWORD=$(secret DB_PASSWORD)
SECRET_KEY_BASE=$(secret SECRET_KEY_BASE)
LAGO_ENCRYPTION_PRIMARY_KEY=$(secret LAGO_ENCRYPTION_PRIMARY_KEY)
LAGO_ENCRYPTION_DETERMINISTIC_KEY=$(secret LAGO_ENCRYPTION_DETERMINISTIC_KEY)
LAGO_ENCRYPTION_KEY_DERIVATION_SALT=$(secret LAGO_ENCRYPTION_KEY_DERIVATION_SALT)

# Lago signs webhooks and tokens with an RSA key, passed as base64 PEM.
if [ ! -s "$STATE/rsa.pem" ]; then
  openssl genrsa -out "$STATE/rsa.pem" 2048 2>/dev/null
  chmod 600 "$STATE/rsa.pem"
fi
LAGO_RSA_PRIVATE_KEY=$(base64 -w0 "$STATE/rsa.pem")
mkdir -p "$DATA/storage"
# The web app reads its settings from env-config.js; follow the browser's address.
[ -d /opt/lago-front ] && cat > /opt/lago-front/env-config.js <<JS
window.API_URL = window.location.origin
window.LAGO_DOMAIN = ""
window.APP_ENV = "production"
window.LAGO_OAUTH_PROXY_URL = "https://proxy.getlago.com"
window.LAGO_DISABLE_SIGNUP = "${LAGO_DISABLE_SIGNUP:-false}"
window.LAGO_SELF_SERVE_ENABLED = ""
window.LAGO_US_FRONT_URL = ""
window.LAGO_EU_FRONT_URL = ""
window.LAGO_RECAPTCHA_SITE_KEY = ""
window.LAGO_BILLING_ACCOUNTS_URL = ""
window.SENTRY_DSN = ""
window.LAGO_DISABLE_PDF_GENERATION = "true"
window.LAGO_SUPERSET_URL = ""
JS

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = api ]; then
    mkdir -p "$d/app/storage"
    mountpoint -q "$d/app/storage" || mount --bind "$DATA/storage" "$d/app/storage" 2>/dev/null \
      || log "WARNING: could not bind $DATA/storage to $d/app/storage"
    own=$(awk -F: -v u='nonroot' '$1==u||$3==u{print $3":"$4; exit}' "$d/etc/passwd" 2>/dev/null || true)
    [ -n "$own" ] && chown -R "$own" "$DATA/storage" 2>/dev/null || true
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 8082 5432 6379 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;" ;;
  esac
fi
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" "$NGINX_TPL" > "$NGINX_OUT"

mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

write_env api "$TZV" \
  "RAILS_ENV=production" \
  "RAILS_LOG_TO_STDOUT=true" \
  "DATABASE_URL=postgresql://lago:${DB_PASSWORD}@127.0.0.1:5432/lago?search_path=public" \
  "REDIS_URL=redis://127.0.0.1:6379" \
  "LAGO_REDIS_CACHE_URL=redis://127.0.0.1:6379" \
  "SECRET_KEY_BASE=${SECRET_KEY_BASE}" \
  "LAGO_RSA_PRIVATE_KEY=${LAGO_RSA_PRIVATE_KEY}" \
  "LAGO_ENCRYPTION_PRIMARY_KEY=${LAGO_ENCRYPTION_PRIMARY_KEY}" \
  "LAGO_ENCRYPTION_DETERMINISTIC_KEY=${LAGO_ENCRYPTION_DETERMINISTIC_KEY}" \
  "LAGO_ENCRYPTION_KEY_DERIVATION_SALT=${LAGO_ENCRYPTION_KEY_DERIVATION_SALT}" \
  "LAGO_API_URL=${PUBLIC_URL}" \
  "LAGO_FRONT_URL=${PUBLIC_URL}" \
  "LAGO_SIDEKIQ_WEB=false" \
  "LAGO_DISABLE_PDF_GENERATION=true" \
  "LAGO_DISABLE_SEGMENT=true" \
  "LAGO_OAUTH_PROXY_URL=https://proxy.getlago.com" \
  "LAGO_PDF_URL=http://127.0.0.1:3001"
pass_env api 'LAGO_DISABLE_SIGNUP|LAGO_FROM_EMAIL|LAGO_SMTP_[A-Z]+|LAGO_WEBHOOK_ALLOW_PRIVATE_URLS|LAGO_USE_AWS_S3|LAGO_AWS_S3_[A-Z_]+|GOOGLE_AUTH_[A-Z_]+'
printf '%s\n' '/bin/bash' '-c' './scripts/migrate.sh && rm -f ./tmp/pids/server.pid && exec bundle exec rails s -b 127.0.0.1 -p 3000' > "$RUN/api.argv"

write_env worker "$TZV" \
  "RAILS_ENV=production" \
  "RAILS_LOG_TO_STDOUT=true" \
  "DATABASE_URL=postgresql://lago:${DB_PASSWORD}@127.0.0.1:5432/lago?search_path=public" \
  "REDIS_URL=redis://127.0.0.1:6379" \
  "LAGO_REDIS_CACHE_URL=redis://127.0.0.1:6379" \
  "SECRET_KEY_BASE=${SECRET_KEY_BASE}" \
  "LAGO_RSA_PRIVATE_KEY=${LAGO_RSA_PRIVATE_KEY}" \
  "LAGO_ENCRYPTION_PRIMARY_KEY=${LAGO_ENCRYPTION_PRIMARY_KEY}" \
  "LAGO_ENCRYPTION_DETERMINISTIC_KEY=${LAGO_ENCRYPTION_DETERMINISTIC_KEY}" \
  "LAGO_ENCRYPTION_KEY_DERIVATION_SALT=${LAGO_ENCRYPTION_KEY_DERIVATION_SALT}" \
  "LAGO_API_URL=${PUBLIC_URL}" \
  "LAGO_FRONT_URL=${PUBLIC_URL}" \
  "LAGO_SIDEKIQ_WEB=false" \
  "LAGO_DISABLE_PDF_GENERATION=true" \
  "LAGO_DISABLE_SEGMENT=true" \
  "LAGO_OAUTH_PROXY_URL=https://proxy.getlago.com" \
  "LAGO_PDF_URL=http://127.0.0.1:3001"
pass_env worker 'LAGO_FROM_EMAIL|LAGO_SMTP_[A-Z]+|LAGO_WEBHOOK_ALLOW_PRIVATE_URLS|LAGO_USE_AWS_S3|LAGO_AWS_S3_[A-Z_]+'
echo api > "$RUN/worker.rootfs"
printf '%s\n' '/bin/bash' '-c' 'exec bundle exec sidekiq -C config/sidekiq/sidekiq.yml' > "$RUN/worker.argv"

write_env clock "$TZV" \
  "RAILS_ENV=production" \
  "RAILS_LOG_TO_STDOUT=true" \
  "DATABASE_URL=postgresql://lago:${DB_PASSWORD}@127.0.0.1:5432/lago?search_path=public" \
  "REDIS_URL=redis://127.0.0.1:6379" \
  "LAGO_REDIS_CACHE_URL=redis://127.0.0.1:6379" \
  "SECRET_KEY_BASE=${SECRET_KEY_BASE}" \
  "LAGO_RSA_PRIVATE_KEY=${LAGO_RSA_PRIVATE_KEY}" \
  "LAGO_ENCRYPTION_PRIMARY_KEY=${LAGO_ENCRYPTION_PRIMARY_KEY}" \
  "LAGO_ENCRYPTION_DETERMINISTIC_KEY=${LAGO_ENCRYPTION_DETERMINISTIC_KEY}" \
  "LAGO_ENCRYPTION_KEY_DERIVATION_SALT=${LAGO_ENCRYPTION_KEY_DERIVATION_SALT}" \
  "LAGO_API_URL=${PUBLIC_URL}" \
  "LAGO_FRONT_URL=${PUBLIC_URL}" \
  "LAGO_SIDEKIQ_WEB=false" \
  "LAGO_DISABLE_PDF_GENERATION=true" \
  "LAGO_DISABLE_SEGMENT=true" \
  "LAGO_OAUTH_PROXY_URL=https://proxy.getlago.com" \
  "LAGO_PDF_URL=http://127.0.0.1:3001"
echo api > "$RUN/clock.rootfs"
printf '%s\n' '/bin/bash' '-c' 'exec bundle exec clockwork ./clock.rb' > "$RUN/clock.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Sign up on the first visit; the first account owns the organization."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

pg_setup /usr/lib/postgresql/17/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='lago'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE lago LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE lago PASSWORD '${DB_PASSWORD}';" -c "ALTER ROLE lago SUPERUSER;"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='lago'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE lago OWNER lago;"
pg_stop_local

chown redis:redis "$DATA/redis"


log "starting PostgreSQL, Redis, api, worker, clock and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
