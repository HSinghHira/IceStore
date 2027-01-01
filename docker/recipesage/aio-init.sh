#!/bin/bash
# RecipeSage all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7840}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7840, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/redis" "$DATA/media"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret GRIP_KEY 32
DB_PASSWORD=$(secret DB_PASSWORD)
GRIP_KEY=$(secret GRIP_KEY)

mkdir -p "$DATA/media"
PP=/opt/rootfs/pushpin/etc/pushpin
if [ -f "$PP/pushpin.conf" ]; then
  sed -i "s/^sig_key=.*/sig_key=${GRIP_KEY}/" "$PP/pushpin.conf"
  echo "* 127.0.0.1:3000,over_http" > "$PP/routes"
fi

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = api ]; then
    mkdir -p "$d/rs-media"
    mountpoint -q "$d/rs-media" || mount --bind "$DATA/media" "$d/rs-media" 2>/dev/null \
      || log "WARNING: could not bind $DATA/media to $d/rs-media"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 80 3000 5432 5560 5561 5562 5563 6379 7999 5432 6379 "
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

write_env pushpin "$TZV"

write_env static "$TZV"

write_env api "$TZV" \
  "API_PUBLIC_BASE_URL=${PUBLIC_URL}/api" \
  "GRIP_KEY=${GRIP_KEY}" \
  "GRIP_URL=http://127.0.0.1:5561/" \
  "POSTGRES_DB=recipesage" \
  "POSTGRES_USER=recipesage" \
  "POSTGRES_PASSWORD=${DB_PASSWORD}" \
  "POSTGRES_HOST=127.0.0.1" \
  "POSTGRES_PORT=5432" \
  "POSTGRES_SSL=false" \
  "POSTGRES_LOGGING=false" \
  "DATABASE_SSL=false" \
  "DATABASE_URL=postgresql://recipesage:${DB_PASSWORD}@127.0.0.1:5432/recipesage" \
  "JOB_QUEUE_REDIS_HOST=127.0.0.1" \
  "ENVIRONMENT=selfhost" \
  "NODE_ENV=selfhost" \
  "NODE_OPTIONS=--max-old-space-size=400" \
  "MALLOC_ARENA_MAX=2" \
  "FILESYSTEM_STORAGE_PATH=/rs-media" \
  "STORAGE_TYPE=filesystem" \
  "VERBOSE=false" \
  "VERSION=selfhost" \
  "STRIPE_SK=" \
  "GCM_KEYPAIR=" \
  "SENTRY_DSN=" \
  "STRIPE_WEBHOOK_SECRET=" \
  "AI_PROVIDER=${AI_PROVIDER:-openrouter}" \
  "AI_MODEL_WEBPAGE=${AI_MODEL_WEBPAGE:-google/gemini-2.5-flash-lite}" \
  "AI_MODEL_TEXT=${AI_MODEL_TEXT:-google/gemini-2.5-flash-lite}" \
  "AI_MODEL_OCR=${AI_MODEL_OCR:-google/gemini-2.5-flash}" \
  "AI_MODEL_DOCUMENT=${AI_MODEL_DOCUMENT:-google/gemini-2.5-flash}" \
  "AI_MODEL_MODERATION=${AI_MODEL_MODERATION:-google/gemini-2.5-flash}" \
  "AI_MODEL_VISION=${AI_MODEL_VISION:-anthropic/claude-sonnet-4.6}" \
  "AI_MODEL_NUTRITION=${AI_MODEL_NUTRITION:-google/gemini-2.5-flash-lite}" \
  "AI_MODEL_ASSISTANT=${AI_MODEL_ASSISTANT:-anthropic/claude-sonnet-4.6}" \
  "AI_MODEL_ASSISTANT_LOW=${AI_MODEL_ASSISTANT_LOW:-google/gemini-2.5-flash}" \
  "GROCERY_CATEGORIZER_URL=${GROCERY_CATEGORIZER_URL:-https://grocery-categorizer.recipesage.com/}"
pass_env api 'DISABLE_REGISTRATION|AI_API_KEY|AI_API_BASE_URL|SCRAPFLY_API_KEY|MAX_IMPORT_FILE_SIZE_MB'
printf '%s\n' './scripts/selfhost-startup.sh' > "$RUN/api.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

pg_setup /usr/lib/postgresql/16/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='recipesage'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE recipesage LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE recipesage PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='recipesage'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE recipesage OWNER recipesage;"
pg_stop_local

chown redis:redis "$DATA/redis"


log "starting PostgreSQL, Redis, pushpin, static, api and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
