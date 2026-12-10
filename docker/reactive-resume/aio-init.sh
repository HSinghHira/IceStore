#!/bin/bash
# First thing that runs in the container. Makes secrets, writes each
# service's environment, prepares the database, then hands over to
# supervisord.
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
# cred_add, prep_chroots, pg_*.
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- public address: Reactive Resume's APP_URL ----
# Sign-in (Better Auth) only accepts requests from this address, and public
# resume links and upload URLs are built from it, so it must be the address
# people type.
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7152}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings"
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}
hostport=${hostport%%/*}
host=${hostport%%:*}
log "Reactive Resume works at $PUBLIC_URL (open it at exactly that address)"

# ---- one folder per stateful service under /data ----
# postgres/: accounts and resumes. uploads/: pictures and exported files
# (upstream's /app/data, local storage).
STATE=$DATA/state
UPLOADS=$DATA/uploads
mkdir -p "$STATE/overrides" "$DATA/postgres" "$UPLOADS"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

# ---- secrets: made once, kept in /data/state/secrets.env forever ----
# PG_PASSWORD: postgres superuser. RR_DB_PASSWORD: the "reactive_resume"
# role. AUTH_SECRET signs sessions and encrypts two-factor secrets, and
# ENCRYPTION_SECRET encrypts saved AI keys: neither may change after the first
# start.
ensure_secret PG_PASSWORD 16
ensure_secret RR_DB_PASSWORD 16
ensure_secret AUTH_SECRET 32
ensure_secret ENCRYPTION_SECRET 32
PG_PASSWORD=$(secret PG_PASSWORD)
RR_DB_PASSWORD=$(secret RR_DB_PASSWORD)

# ---- CREDENTIALS banner, printed on every boot once the app answers ----
SHOW_URL=$(cred_url "$PUBLIC_URL")
cred_reset
cred_add URL "$SHOW_URL"
cred_note "Create your account on first visit (Sign up). No email is needed to sign up."
if [ "${FLAG_DISABLE_SIGNUPS:-}" = true ]; then
  cred_note "FLAG_DISABLE_SIGNUPS is true: only existing accounts can sign in."
fi

# ---- hostnames from upstream's compose.yml, all pointed at 127.0.0.1 ----
if ! grep -q 'reactive_resume' "$HOSTS"; then
  echo "127.0.0.1 postgres reactive_resume" >> "$HOSTS"
fi

# ---- chroot services: the generic part is prep_chroots (lib.sh) ----
chroot_extra() {
  local d=$1 name=$2
  # APP-SPECIFIC: /data/uploads is the app's /app/data (local storage). The
  # app runs as "node" and checks at start that the folder is writable.
  if [ "$name" = resume ]; then
    mkdir -p "$d/app/data"
    if ! mountpoint -q "$d/app/data"; then
      mount --bind "$UPLOADS" "$d/app/data" 2>/dev/null \
        || log "WARNING: could not bind $UPLOADS to $d/app/data; uploads would be lost on update"
    fi
    local uid
    uid=$(awk -F: '$1=="node"{print $3":"$4}' "$d/etc/passwd" 2>/dev/null || true)
    [ -n "$uid" ] && chown -R "$uid" "$UPLOADS"
  fi
  return 0
}
prep_chroots

# ---- gateway: also listen on the PUBLIC_URL port, so services that call
# ---- PUBLIC_URL from inside the container reach the gateway ----
PUBLIC_PORT=""
[[ $hostport == *:* ]] && PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 5432 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) log "PUBLIC_URL port $PUBLIC_PORT is used inside the container; internal calls to $PUBLIC_URL may fail" ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;"
       log "also listening on $PUBLIC_PORT inside the container so services can reach $PUBLIC_URL" ;;
  esac
fi

# Host is localhost (PUBLIC_URL not set yet): anyone on another address gets
# a note saying what to set, not a sign-in that fails.
GUARD_FILE=$(dirname "$NGINX_OUT")/aio-guard.conf
case $host in
  localhost|127.0.0.1)
    cat > "$GUARD_FILE" <<'EOF'
if ($host !~* "^(localhost|127\.0\.0\.1)$") {
    return 503 "Reactive Resume is not set up for this address yet.\n\nPUBLIC_URL still has no ZimaOS IP in it, so sign-in would not work here.\n\nOpen the Reactive Resume app settings in ZimaOS, set PUBLIC_URL to http://$host:7152 and save. The app restarts and then works at that address.\n";
}
EOF
    ;;
  *) : > "$GUARD_FILE" ;;
esac
sed_escape() { printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'; }
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" \
    -e "s/@GUARD_FILE@/$(sed_escape "$GUARD_FILE")/g" \
    "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

# From upstream's compose.yml and .env.example, with the database on
# 127.0.0.1 and every secret made above. The gateway is the only proxy in
# front of the app, so it is the one address trusted for X-Forwarded-For.
write_env resume "$TZV" \
  "NODE_ENV=production" \
  "PORT=3000" \
  "APP_URL=$PUBLIC_URL" \
  "DATABASE_URL=postgresql://reactive_resume:$RR_DB_PASSWORD@127.0.0.1:5432/reactive_resume" \
  "AUTH_SECRET=$(secret AUTH_SECRET)" \
  "ENCRYPTION_SECRET=$(secret ENCRYPTION_SECRET)" \
  "LOCAL_STORAGE_PATH=/app/data" \
  "TRUSTED_PROXIES=127.0.0.1"

# ---- settings: the README variables: list (Apps/reactive-resume/) ----
# Reactive Resume reads these itself on every start and treats a blank value
# as unset; pass_env skips blank ones too, so they mean "default".
pass_env resume 'SMTP_(HOST|PORT|USER|PASS|FROM|SECURE)'
pass_env resume 'FLAG_(DISABLE_SIGNUPS|DISABLE_EMAIL_AUTH|ENABLE_GUEST_LOGIN|DISABLE_IMAGE_PROCESSING|DISABLE_API_RATE_LIMIT|ALLOW_UNSAFE_AI_BASE_URL)'
pass_env resume '(GOOGLE|GITHUB|LINKEDIN)_CLIENT_(ID|SECRET)'
pass_env resume 'OAUTH_(PROVIDER_NAME|CLIENT_ID|CLIENT_SECRET|DISCOVERY_URL|AUTHORIZATION_URL|TOKEN_URL|USER_INFO_URL|SCOPES)'
pass_env resume 'AI_(PROVIDER|MODEL|API_KEY|BASE_URL|REQUEST_TIMEOUT_MS|TEST_TIMEOUT_MS)'
pass_env resume 'S3_(ACCESS_KEY_ID|SECRET_ACCESS_KEY|BUCKET|REGION|ENDPOINT|FORCE_PATH_STYLE)'
pass_env resume 'ROOT_RESUME_ID|REDIS_URL|STORAGE_BACKEND'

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
pg_setup /usr/lib/postgresql/18/bin

if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums

  # Upstream's compose connects as the Postgres superuser, so the
  # "reactive_resume" role is one too and the migrations behave the same.
  pg_start_local
  pg_psql \
    -c "CREATE ROLE reactive_resume LOGIN SUPERUSER PASSWORD '${RR_DB_PASSWORD}';" \
    -c "CREATE DATABASE reactive_resume OWNER reactive_resume;"
  pg_stop_local
  log "first start: database ready"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
