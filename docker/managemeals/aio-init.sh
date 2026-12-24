#!/bin/bash
# First thing that runs in the container. Makes secrets, writes each
# service's environment, then hands over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
META=${AIO_META:-/opt/meta}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
GATEWAY_PORT=8080

# Shared IceStore helpers (docker/_common/lib.sh): log, ensure_secret, secret,
# cred_add, prep_chroots.
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- public address: only used for links in emails ----
# The web app follows the address in the browser (the gateway passes it on),
# so ManageMeals works from localhost, the LAN IP and a domain at once.
PUBLIC_URL=${PUBLIC_URL:-http://localhost:7527}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac

# ---- one folder per stateful service under /data ----
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/mongo" "$DATA/valkey" "$DATA/typesense"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"
if id redis >/dev/null 2>&1; then chown -R redis:redis "$DATA/valkey"; fi

# ---- secrets: made once, kept in /data/state/secrets.env forever ----
# The JWT secrets sign sign-ins, email checks and password resets (changing
# them signs everyone out). TYPESENSE_KEY: the search server's API key.
# INFRA_KEY: shared by the web app and the API.
ensure_secret ACCESS_JWT_SECRET 32
ensure_secret REFRESH_JWT_SECRET 32
ensure_secret EMAIL_VERIFY_JWT_SECRET 32
ensure_secret RESET_PASS_JWT_SECRET 32
ensure_secret TYPESENSE_KEY 24
ensure_secret INFRA_KEY 24
TYPESENSE_KEY=$(secret TYPESENSE_KEY)
INFRA_KEY=$(secret INFRA_KEY)

# ---- hostnames from upstream's docker-compose, all pointed at 127.0.0.1 ----
if ! grep -q 'manage-meals-api' "$HOSTS"; then
  echo "127.0.0.1 mongo valkey typesense recipe-scraper search-sync manage-meals-api manage-meals-web" >> "$HOSTS"
fi

# ---- chroot services: the generic part is prep_chroots (lib.sh) ----
# MongoDB and Typesense keep their data in /data inside their images; those
# folders come from /data/mongo and /data/typesense here.
chroot_extra() {
  local d=$1 name=$2 src=""
  case $name in
    mongo)     src=$DATA/mongo;     mkdir -p "$d/data/db"; d=$d/data/db ;;
    typesense) src=$DATA/typesense; mkdir -p "$d/data";    d=$d/data ;;
    *) return 0 ;;
  esac
  if ! mountpoint -q "$d"; then
    mount --bind "$src" "$d" 2>/dev/null \
      || log "WARNING: could not bind $src to $d; $name data will not survive an update"
  fi
  return 0
}
prep_chroots

# ---- gateway: also listen on the PUBLIC_URL port ----
hostport=${PUBLIC_URL#*://}
hostport=${hostport%%/*}
PUBLIC_PORT=""
[[ $hostport == *:* ]] && PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 3001 6379 8000 8108 27017 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) log "PUBLIC_URL port $PUBLIC_PORT is used inside the container; internal calls to $PUBLIC_URL may fail" ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;" ;;
  esac
fi
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

MONGO=("MONGO_URL=mongodb://127.0.0.1:27017/" "MONGO_DB=manage_meals")
TS=("TYPESENSE_HOST=127.0.0.1" "TYPESENSE_PORT=8108" "TYPESENSE_API_KEY=$TYPESENSE_KEY")
PW_MIN="PASSWORD_MIN_LENGTH=${PASSWORD_MIN_LENGTH:-6}"

# The mongo image's entrypoint runs mongo-init.js in this database on a new
# install.
write_env mongo "$TZV" "MONGO_INITDB_DATABASE=manage_meals"

write_env typesense "$TZV" \
  "TYPESENSE_DATA_DIR=/data" \
  "TYPESENSE_API_KEY=$TYPESENSE_KEY" \
  "TYPESENSE_API_ADDRESS=127.0.0.1" \
  "TYPESENSE_API_PORT=8108" \
  "TYPESENSE_ENABLE_CORS=true"

write_env scraper "$TZV"

write_env search "$TZV" "${MONGO[@]}" "${TS[@]}"

# From upstream's docker-compose.selfhost.yaml and .env.example.
write_env api "$TZV" \
  "${MONGO[@]}" "${TS[@]}" \
  "REDIS_URL=redis://127.0.0.1:6379" \
  "ACCESS_JWT_SECRET=$(secret ACCESS_JWT_SECRET)" \
  "REFRESH_JWT_SECRET=$(secret REFRESH_JWT_SECRET)" \
  "EMAIL_VERIFY_JWT_SECRET=$(secret EMAIL_VERIFY_JWT_SECRET)" \
  "RESET_PASS_JWT_SECRET=$(secret RESET_PASS_JWT_SECRET)" \
  "EMAIL_VERIFY_JWT_EXPIRE_SEC=172800" \
  "RESET_PASS_JWT_EXPIRE_SEC=7200" \
  "AUTH_ACCESS_TOKEN_EXPIRE_SEC=600" \
  "AUTH_REFRESH_TOKEN_EXPIRE_SEC=2629746" \
  "RECIPE_SCRAPER_URL=http://127.0.0.1:8000" \
  "INFRA_ENDPOINT_KEY=$INFRA_KEY" \
  "APP_URL=$PUBLIC_URL" \
  "$PW_MIN" \
  "USER_REGISTER_ENABLED=${USER_REGISTER_ENABLED:-true}"

# The web app follows the browser's address through the gateway's
# X-Forwarded-Host/Proto headers instead of a fixed ORIGIN.
write_env web "$TZV" \
  "HOST=127.0.0.1" \
  "PORT=3001" \
  "PROTOCOL_HEADER=x-forwarded-proto" \
  "HOST_HEADER=x-forwarded-host" \
  "BODY_SIZE_LIMIT=Infinity" \
  "API_URL=http://127.0.0.1:3000/v1" \
  "INFRA_ENDPOINT_KEY=$INFRA_KEY" \
  "COOKIE_ACCESS_TOKEN=mmeals_access_token" \
  "COOKIE_REFRESH_TOKEN=mmeals_refresh_token" \
  "COOKIE_ACCESS_TOKEN_EXPIRE_SEC=600" \
  "COOKIE_REFRESH_TOKEN_EXPIRE_SEC=2629746" \
  "PUBLIC_MAIN_TITLE=${PUBLIC_MAIN_TITLE:-ManageMeals}" \
  "$PW_MIN" \
  "PUBLIC_MOCK_INSTANCE=no" \
  "PUBLIC_SHOW_SUBSCRIPTION_PAGE=false" \
  "PUBLIC_UMAMI_ANALYTICS_ENABLED=false" \
  "PUBLIC_SHOW_AI_PROMO=false" \
  "PUBLIC_SHOW_MOBILE_APPS=false" \
  "PUBLIC_SHOW_SCREEN_RECORDINGS=false" \
  "PUBLIC_ENABLE_GOOGLE_OAUTH=false"

# ---- settings: the README variables: list (Apps/managemeals/) ----
# The API reads these itself; blank ones are skipped, so they mean "default".
pass_env api 'SMTP_(HOST|USER|PASS|PORT|DEFAULT_FROM)|EMAIL_VERIFY_ENABLED|HELP_CONTACT_EMAIL|ITEMS_PER_PAGE|MAX_FILE_SIZE_BYTES'
pass_env api 'S3_(KEY|SECRET|ENDPOINT|REGION|BUCKET)'
pass_env web 'PUBLIC_EMAIL_VERIFY_ENABLED'

# Files in /data/state/overrides/<service>.env are appended last, so users can
# change any service setting without rebuilding the image.
for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

# ---- CREDENTIALS banner, printed on every boot once the app answers ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Register your account on first visit (Sign up). Set USER_REGISTER_ENABLED to false afterwards to close sign-ups."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
