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

# ---- public address ----
# Safebucket only accepts requests from this address (CORS and CSRF checks),
# and the browser uploads and downloads files with links signed for it, so
# it must be the address people really open.
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7526}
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
host=${hostport%:*}

# ---- one folder per stateful service under /data ----
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/silo" "$DATA/app/notifications" "$DATA/app/activity"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

# ---- secrets: made once, kept in /data/state/secrets.env forever ----
# S3_SECRET: the Silo storage login. TOKEN_SECRET signs sign-ins (changing it
# signs everyone out). MFA_KEY encrypts two-factor secrets: never change it.
# ADMIN_PASSWORD: the first admin's password, unless APP__ADMIN_PASSWORD is set.
ensure_secret S3_SECRET 20
ensure_secret TOKEN_SECRET 32
ensure_secret MFA_KEY 16
ensure_secret ADMIN_PASSWORD 9
S3_KEY=safebucket
S3_SECRET=$(secret S3_SECRET)
S3_REGION=us-east-1
S3_BUCKET=safebucket-files
ADMIN_PASSWORD_V=${APP__ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}
ADMIN_EMAIL_V=${APP__ADMIN_EMAIL:-admin@example.com}
case $ADMIN_EMAIL_V in
  CHANGEME*) log "APP__ADMIN_EMAIL is still $ADMIN_EMAIL_V: set your own email in the app settings" ;;
esac

# ---- hostnames from upstream's docker-compose, all pointed at 127.0.0.1 ----
if ! grep -q ' bucket safebucket' "$HOSTS"; then
  echo "127.0.0.1 bucket safebucket" >> "$HOSTS"
fi

# ---- gateway ----
# Also listen on the PUBLIC_URL port inside the container.
PUBLIC_PORT=""
[[ $hostport == *:* ]] && PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 8081 9000 9001 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) log "PUBLIC_URL port $PUBLIC_PORT is used inside the container; internal calls to $PUBLIC_URL may fail" ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;" ;;
  esac
fi
# PUBLIC_URL still on localhost: anyone on another address gets a note
# instead of a page whose sign-in and uploads fail.
GUARD_FILE=$(dirname "$NGINX_OUT")/aio-guard.conf
case $host in
  localhost|127.0.0.1)
    cat > "$GUARD_FILE" <<'EOF'
if ($host !~* "^(localhost|127\.0\.0\.1)$") {
    return 503 "Safebucket is not set up for this address yet.\n\nOpen the Safebucket app settings in ZimaOS, set PUBLIC_URL to http://$host:7526 and save.\n";
}
EOF
    ;;
  *) : > "$GUARD_FILE" ;;
esac
sed_escape() { printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'; }
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" \
    -e "s/@S3_BUCKET@/$S3_BUCKET/g" -e "s/@GUARD_FILE@/$(sed_escape "$GUARD_FILE")/g" \
    "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

write_env silo "$TZV" \
  "MINIO_ROOT_USER=$S3_KEY" \
  "MINIO_ROOT_PASSWORD=$S3_SECRET" \
  "MINIO_SITE_REGION=$S3_REGION" \
  "MINIO_BROWSER=off"

# Read by run-svc.sh before the app starts, to make the bucket.
write_env s3 "S3_KEY=$S3_KEY" "S3_SECRET=$S3_SECRET" "S3_REGION=$S3_REGION" "S3_BUCKET=$S3_BUCKET"

# From upstream's deployments/local/lite/.env, with SQLite and every folder in
# /data, Silo instead of RustFS (Safebucket's "minio" storage type) and the
# app on 8081 behind the gateway.
write_env app "$TZV" \
  "APP__PROFILE=default" \
  "APP__PORT=8081" \
  "APP__API_URL=$PUBLIC_URL" \
  "APP__WEB_URL=$PUBLIC_URL" \
  "APP__ALLOWED_ORIGINS=$PUBLIC_URL" \
  "APP__TRUSTED_PROXIES=127.0.0.1/32,::1/128" \
  "APP__TOKEN_SECRET=$(secret TOKEN_SECRET)" \
  "APP__MFA_ENCRYPTION_KEY=$(secret MFA_KEY)" \
  "APP__ADMIN_EMAIL=$ADMIN_EMAIL_V" \
  "APP__ADMIN_PASSWORD=$ADMIN_PASSWORD_V" \
  "APP__STATIC_FILES__ENABLED=true" \
  "STORAGE__TYPE=minio" \
  "STORAGE__MINIO__BUCKET_NAME=$S3_BUCKET" \
  "STORAGE__MINIO__ENDPOINT=127.0.0.1:9000" \
  "STORAGE__MINIO__EXTERNAL_ENDPOINT=$PUBLIC_URL" \
  "STORAGE__MINIO__CLIENT_ID=$S3_KEY" \
  "STORAGE__MINIO__CLIENT_SECRET=$S3_SECRET" \
  "STORAGE__MINIO__REGION=$S3_REGION" \
  "DATABASE__TYPE=sqlite" \
  "DATABASE__SQLITE__PATH=$DATA/app/safebucket.db" \
  "CACHE__TYPE=memory" \
  "EVENTS__TYPE=memory" \
  "EVENTS__QUEUES__NOTIFICATIONS__NAME=safebucket-notifications" \
  "EVENTS__QUEUES__BUCKET_EVENTS__NAME=safebucket-bucket-events" \
  "EVENTS__QUEUES__OBJECT_DELETION__NAME=safebucket-object-deletion" \
  "NOTIFIER__TYPE=${NOTIFIER__TYPE:-filesystem}" \
  "NOTIFIER__FILESYSTEM__DIRECTORY=$DATA/app/notifications" \
  "ACTIVITY__TYPE=filesystem" \
  "ACTIVITY__FILESYSTEM__DIRECTORY=$DATA/app/activity" \
  "AUTH__PROVIDERS__KEYS=local" \
  "AUTH__PROVIDERS__LOCAL__NAME=local" \
  "AUTH__PROVIDERS__LOCAL__TYPE=local" \
  "AUTH__PROVIDERS__LOCAL__SHARING__ALLOWED=true" \
  "GOGC=${GOGC:-50}"

# ---- settings: the README variables: list (Apps/safebucket/) ----
# Safebucket reads these itself on every start; blank ones are skipped, so
# they mean "default".
pass_env app 'APP__(LOG_LEVEL|TRASH_RETENTION_DAYS|MAX_FILE_VERSIONS|MAX_UPLOAD_SIZE|ACCESS_TOKEN_EXPIRY|REFRESH_TOKEN_EXPIRY|ALLOW_CUSTOM_SHARE_IDS|COOKIE_SECURE_FORCE)'
pass_env app 'NOTIFIER__SMTP__[A-Z_]+'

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
cred_add EMAIL "$ADMIN_EMAIL_V"
cred_add PASSWORD "$ADMIN_PASSWORD_V"
cred_note "Safebucket resets the admin to this email and password on every start; change them with APP__ADMIN_EMAIL and APP__ADMIN_PASSWORD."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
