#!/bin/bash
# First thing that runs in the container. Makes secrets, writes each service's
# environment, prepares the database, then hands over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
META=${AIO_META:-/opt/meta}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
GATEWAY_PORT=8080

# Shared IceStore helpers: log, ensure_secret, secret, cred_add (docker/_common).
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- public address: Rybbit's BASE_URL. It goes into invitation and email
# ---- links; the gateway lets browsers use any address (nginx.conf.tpl). ----
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7573}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: Rybbit works anyway, but put your ZimaOS IP there in the app settings so invitation and email links point at it"
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
scheme=${PUBLIC_URL%%://*}
hostport=${PUBLIC_URL#*://}
hostport=${hostport%%/*}
BASE_ORIGIN="$scheme://$hostport"

# Upstream marks the sign-in cookie Secure; browsers drop that on http.
INSECURE_COOKIES=0
if [ "$scheme" = http ]; then
  INSECURE_COOKIES=1
  log "PUBLIC_URL is plain http, so the sign-in cookie is sent without the Secure flag"
fi

# ---- one folder per stateful service under /data ----
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/postgres" "$DATA/redis" "$DATA/clickhouse"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"
chown redis:redis "$DATA/redis" 2>/dev/null || true

# ---- secrets: made once, kept in /data/state/secrets.env forever ----
ensure_secret PG_PASSWORD 16
ensure_secret REDIS_PASSWORD 16
ensure_secret CLICKHOUSE_PASSWORD 16
# The read-only ClickHouse user the backend makes for custom queries.
ensure_secret CLICKHOUSE_QUERY_PASSWORD 16
# Signs sign-ins and visitor IDs; changing it signs everyone out.
ensure_secret BETTER_AUTH_SECRET 32

PG_PASSWORD=$(secret PG_PASSWORD)
REDIS_PASSWORD=$(secret REDIS_PASSWORD)
CLICKHOUSE_PASSWORD=$(secret CLICKHOUSE_PASSWORD)
CLICKHOUSE_QUERY_PASSWORD=$(secret CLICKHOUSE_QUERY_PASSWORD)
[ -n "${BETTER_AUTH_SECRET:-}" ] || BETTER_AUTH_SECRET=$(secret BETTER_AUTH_SECRET)
export REDIS_PASSWORD

# ---- CREDENTIALS banner, printed on every boot once Rybbit answers ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Open the URL and sign up: the first account becomes the admin."
cred_note "Then set DISABLE_SIGNUP=true in the app settings so nobody else can."

# ---- hostnames from upstream's docker-compose, all pointed at 127.0.0.1 ----
if ! grep -q ' clickhouse' "$HOSTS"; then
  echo "127.0.0.1 postgres redis clickhouse backend client" >> "$HOSTS"
fi

# ---- chroot services: the generic part is prep_chroots (lib.sh) ----
chroot_extra() {
  local d=$1 name=$2
  # APP-SPECIFIC: ClickHouse keeps every event in /var/lib/clickhouse; its
  # own entrypoint gives the folder to the clickhouse user.
  if [ "$name" = clickhouse ]; then
    mkdir -p "$d/var/lib/clickhouse"
    mountpoint -q "$d/var/lib/clickhouse" || mount --bind "$DATA/clickhouse" "$d/var/lib/clickhouse" 2>/dev/null \
      || log "warning: could not mount $DATA/clickhouse into the clickhouse chroot"
  fi
  return 0
}
[ "${AIO_DRY_RUN:-}" = 1 ] || prep_chroots

# ---- gateway: also listen on the PUBLIC_URL port, so calls to PUBLIC_URL
# ---- from inside the container reach the gateway ----
PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3001 3002 5432 6379 8123 9000 9009 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) log "PUBLIC_URL port $PUBLIC_PORT is used inside the container; internal calls to $PUBLIC_URL may fail" ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;" ;;
  esac
fi
sed_escape() { printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'; }
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" \
    -e "s/@BASE_ORIGIN@/$(sed_escape "$BASE_ORIGIN")/g" \
    "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
TZV="TZ=${TZ:-UTC}"

# Upstream's docker-compose.yml "backend" environment.
write_env backend "$TZV" \
  "NODE_ENV=production" \
  "CLICKHOUSE_HOST=http://127.0.0.1:8123" \
  "CLICKHOUSE_DB=analytics" \
  "CLICKHOUSE_PASSWORD=$CLICKHOUSE_PASSWORD" \
  "CLICKHOUSE_QUERY_PASSWORD=$CLICKHOUSE_QUERY_PASSWORD" \
  "POSTGRES_HOST=127.0.0.1" \
  "POSTGRES_PORT=5432" \
  "POSTGRES_DB=analytics" \
  "POSTGRES_USER=rybbit" \
  "POSTGRES_PASSWORD=$PG_PASSWORD" \
  "REDIS_HOST=127.0.0.1" \
  "REDIS_PORT=6379" \
  "REDIS_PASSWORD=$REDIS_PASSWORD" \
  "BETTER_AUTH_SECRET=$BETTER_AUTH_SECRET" \
  "BASE_URL=$PUBLIC_URL" \
  "ICESTORE_INSECURE_COOKIES=$INSECURE_COOKIES" \
  "CLUSTER_WORKERS=${CLUSTER_WORKERS:-2}" \
  "DASHBOARD_CACHE_TTL_SECONDS=${DASHBOARD_CACHE_TTL_SECONDS:-30}"
# Upstream's "client" environment; the image was built for a backend at /api.
write_env client "$TZV" "NODE_ENV=production" "PORT=3002" "HOSTNAME=127.0.0.1"
# Upstream's "clickhouse" environment.
write_env clickhouse "$TZV" \
  "CLICKHOUSE_DB=analytics" \
  "CLICKHOUSE_USER=default" \
  "CLICKHOUSE_PASSWORD=$CLICKHOUSE_PASSWORD" \
  "CLICKHOUSE_DEFAULT_ACCESS_MANAGEMENT=1"

# pass_env <service> <regex>: copy container variables whose NAME matches the
# regex into that service's env file. Blank values are skipped, so an empty box
# in the app settings means "use the default" instead of "set it to nothing".
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }

# Every optional Rybbit setting from the README Variables list, by its own name.
pass_env backend 'DISABLE_SIGNUP|DISABLE_TELEMETRY|MAPBOX_TOKEN|LITE_DASHBOARD|OPENROUTER_API_KEY|OPENROUTER_MODEL|RESEND_API_KEY|(GOOGLE|GITHUB)_(CLIENT_ID|CLIENT_SECRET)|GOOGLE_REDIRECT_URI|LOG_LEVEL|SESSION_REPLAY_MAX_MB_PER_SESSION|DISABLE_STICKY_IDENTITY|DISABLE_REDIS_ANOMALY|IPVERSE_AS_METADATA_URL'

# Files in /data/state/overrides/<service>.env are appended last, so users can
# change any service setting without rebuilding the image.
for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

# ---- built-in data folders and first-start database ----
pg_setup /usr/lib/postgresql/17/bin

if pg_is_new; then
  log "first start: creating the database"
  pg_initdb

  # Rybbit's own role and database. Its migrations create the tables.
  pg_start_local
  pg_psql \
      -v pw="$PG_PASSWORD" <<'SQL'
CREATE ROLE rybbit LOGIN PASSWORD :'pw';
CREATE DATABASE analytics OWNER rybbit;
SQL
  pg_stop_local
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
