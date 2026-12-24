#!/bin/bash
# First thing that runs in the container. Makes secrets, writes every
# service's environment (from upstream's release/compose.yml), prepares the
# databases, then hands over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
META=${AIO_META:-/opt/meta}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
DOCKERFILE_SRC=${AIO_DOCKERFILE:-/opt/orkyo/Dockerfile.src}
GATEWAY_PORT=8080

. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- PUBLIC_URL (upstream's APP_BASE_URL) ----
# Keycloak's issuer and the sign-in redirect URIs are built from it, so the
# address people open must be set. While it still holds the placeholder,
# run on localhost and show a note to every other address (guard below).
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7670}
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
proto=${PUBLIC_URL%%://*}
hostport=${PUBLIC_URL#*://}
hostport=${hostport%%/*}
host=${hostport%:*}
if [ "$hostport" != "$host" ]; then pub_port=${hostport##*:}
elif [ "$proto" = https ]; then pub_port=443
else pub_port=80; fi
log "Orkyo: $PUBLIC_URL  (sign-in under $PUBLIC_URL/auth)"

# Session cookies may only be "Secure" on https.
if [ "$proto" = https ]; then COOKIE_SECURE_DEFAULT=true; else COOKIE_SECURE_DEFAULT=false; fi

# Orkyo version, from the FROM lines of this image's Dockerfile.
ORKYO_VERSION=$(sed -n 's|^FROM ghcr.io/kymr10n/orkyo-community-api:\([^ ]*\) AS img-api$|\1|p' "$DOCKERFILE_SRC" 2>/dev/null || true)
ORKYO_VERSION=${ORKYO_VERSION:-unknown}

# ---- folders under /data ----
#   /data/postgres  both databases (Orkyo and Keycloak)
#   /data/redis     sessions and Data Protection keys
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/postgres" "$DATA/redis"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

# ---- secrets: made once, kept in /data/state/secrets.env ----
# ORKYO_MASTER_ENCRYPTION_KEY encrypts data at rest: it must never change.
ensure_secret POSTGRES_PASSWORD 16
ensure_secret VALKEY_PASSWORD 16
ensure_secret KEYCLOAK_ADMIN_PASSWORD 12
ensure_secret KEYCLOAK_BACKEND_CLIENT_SECRET 24
ensure_secret KEYCLOAK_PASSWORD_CHECK_CLIENT_SECRET 24
ensure_b64 ORKYO_MASTER_ENCRYPTION_KEY 32
POSTGRES_PASSWORD=$(secret POSTGRES_PASSWORD)
VALKEY_PASSWORD=$(secret VALKEY_PASSWORD)
KEYCLOAK_ADMIN_PASSWORD=$(secret KEYCLOAK_ADMIN_PASSWORD)
KC_BACKEND_SECRET=$(secret KEYCLOAK_BACKEND_CLIENT_SECRET)
KC_CHECK_SECRET=$(secret KEYCLOAK_PASSWORD_CHECK_CLIENT_SECRET)
MASTER_KEY=$(secret ORKYO_MASTER_ENCRYPTION_KEY)
PG_PASSWORD=$POSTGRES_PASSWORD
KEYCLOAK_ADMIN=admin
REALM=orkyo-community
DB=orkyo_community

# ---- upstream's service names all live on 127.0.0.1 ----
if ! grep -q ' orkyo-keycloak' "$HOSTS"; then
  echo "127.0.0.1 db valkey orkyo-keycloak orkyo-api" >> "$HOSTS"
fi

# ---- chroot services ----
chroot_extra() {
  local d=$1 name=$2
  if [ "$name" = keycloak ]; then
    # Keycloak renders realm.json into its import folder on every start.
    chown -R 1000:0 "$d/opt/keycloak/data" 2>/dev/null || true
  fi
  return 0
}
prep_chroots

# One-shot markers from the last run (run-svc.sh waits for fresh ones).
rm -f "$ROOTFS/migrator/tmp/orkyo-migrated" "$RUN/kc-converged"

# ---- gateway ----
EXTRA_LISTEN=""
case $pub_port in
  8080|5000|5432|6379|8180|9000) ;;
  *) EXTRA_LISTEN="listen $pub_port;" ;;
esac
sed_escape() { printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'; }
# PUBLIC_URL still on localhost: anyone on another address gets a note.
GUARD_FILE=$(dirname "$NGINX_OUT")/aio-guard.conf
case $host in
  localhost|127.0.0.1)
    cat > "$GUARD_FILE" <<'GUARD'
if ($host !~* "^(localhost|127\.0\.0\.1)$") {
    return 503 "Orkyo is not set up for this address yet.\n\nPUBLIC_URL still has no ZimaOS IP in it, so sign-in would send you to localhost.\n\nOpen the Orkyo app settings in ZimaOS, set PUBLIC_URL to http://$host:7670 and save. Orkyo restarts and then opens here.\n";
}
GUARD
    ;;
  *) : > "$GUARD_FILE" ;;
esac
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" \
    -e "s/@GUARD_FILE@/$(sed_escape "$GUARD_FILE")/g" "$NGINX_TPL" > "$NGINX_OUT"

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"
CONN="Host=127.0.0.1;Port=5432;Database=$DB;Username=orkyo;Password=$POSTGRES_PASSWORD"
VALKEY="127.0.0.1:6379,password=$VALKEY_PASSWORD,abortConnect=false"
KC_PUBLIC="$PUBLIC_URL/auth"

# Shared by the API and the worker (upstream compose).
COMMON_ENV=(
  "$TZV"
  "ASPNETCORE_ENVIRONMENT=Production"
  "ConnectionStrings__DefaultConnection=$CONN"
  "ORKYO_MASTER_ENCRYPTION_KEY=$MASTER_KEY"
  "KEYCLOAK_URL=$KC_PUBLIC"
  "KEYCLOAK_INTERNAL_URL=http://127.0.0.1:8180"
  "KEYCLOAK_REALM=$REALM"
  "KEYCLOAK_BACKEND_CLIENT_ID=orkyo-backend"
  "KEYCLOAK_BACKEND_CLIENT_SECRET=$KC_BACKEND_SECRET"
  "KEYCLOAK_PASSWORD_CHECK_CLIENT_ID=orkyo-password-check"
  "KEYCLOAK_PASSWORD_CHECK_CLIENT_SECRET=$KC_CHECK_SECRET"
  "OIDC_INTERNAL_AUTHORITY=http://127.0.0.1:8180/realms/$REALM"
  "VALKEY_CONNECTION=$VALKEY"
  "APP_BASE_URL=$PUBLIC_URL"
  "SMTP_PORT=${SMTP_PORT:-587}"
  "SMTP_USE_SSL=${SMTP_USE_SSL:-false}"
  "SMTP_FROM_NAME=${SMTP_FROM_NAME:-Orkyo Community}"
)

write_env api "${COMMON_ENV[@]}" \
  "ASPNETCORE_URLS=http://+:5000" \
  "ASPNETCORE_HTTP_PORTS=5000" \
  "ORKYO_TRANSFER_MAX_ARCHIVE_BYTES=${ORKYO_TRANSFER_MAX_ARCHIVE_BYTES:-94371840}" \
  "OIDC_AUTHORITY=$KC_PUBLIC/realms/$REALM" \
  "CORS_ALLOWED_ORIGINS=${CORS_ALLOWED_ORIGINS:-$PUBLIC_URL}" \
  "BFF_ENABLED=true" \
  "ORKYO_DEPLOYMENT_MODE=self-hosted" \
  "BFF_COOKIE_SECURE=${BFF_COOKIE_SECURE:-$COOKIE_SECURE_DEFAULT}" \
  "BFF_REDIRECT_URI=$PUBLIC_URL/api/auth/bff/callback" \
  "COMMUNITY__TENANTID=00000000-0000-0000-0000-000000000001" \
  "COMMUNITY__TENANTSLUG=community" \
  "COMMUNITY__TENANTNAME=${COMMUNITY__TENANTNAME:-Orkyo Community}" \
  "ORKYO_VERSION=$ORKYO_VERSION"
pass_env api 'ORKYO_STARTER_TEMPLATE|BFF_COOKIE_DOMAIN|BFF_ALLOWED_HOSTS|METRICS_TOKEN|SMTP_(HOST|USERNAME|PASSWORD|FROM_EMAIL)'

write_env worker "${COMMON_ENV[@]}"
pass_env worker 'SMTP_(HOST|USERNAME|PASSWORD|FROM_EMAIL)'

write_env migrator "$TZV" "ORKYO_EDITION=community" "ConnectionStrings__DefaultConnection=$CONN"

write_env keycloak "$TZV" \
  "KC_DB_URL=jdbc:postgresql://127.0.0.1:5432/keycloak" \
  "KC_DB_USERNAME=orkyo" \
  "KC_DB_PASSWORD=$POSTGRES_PASSWORD" \
  "KC_HTTP_ENABLED=true" \
  "KC_HTTP_PORT=8180" \
  "KC_HTTP_HOST=127.0.0.1" \
  "KC_HTTP_MANAGEMENT_PORT=9000" \
  "KC_HOSTNAME=$KC_PUBLIC" \
  "KC_HOSTNAME_BACKCHANNEL_DYNAMIC=true" \
  "KC_HOSTNAME_STRICT=false" \
  "KC_PROXY_HEADERS=xforwarded" \
  "KC_BOOTSTRAP_ADMIN_USERNAME=$KEYCLOAK_ADMIN" \
  "KC_BOOTSTRAP_ADMIN_PASSWORD=$KEYCLOAK_ADMIN_PASSWORD" \
  "APP_BASE_URL=$PUBLIC_URL" \
  "KEYCLOAK_BACKEND_CLIENT_SECRET=$KC_BACKEND_SECRET" \
  "KEYCLOAK_PASSWORD_CHECK_CLIENT_ID=orkyo-password-check" \
  "KEYCLOAK_PASSWORD_CHECK_CLIENT_SECRET=$KC_CHECK_SECRET" \
  "JAVA_OPTS_KC_HEAP=-XX:MaxRAMPercentage=40"

write_env kcconfig "$TZV" \
  "KEYCLOAK_INTERNAL_URL=http://127.0.0.1:8180" \
  "KEYCLOAK_REALM=$REALM" \
  "KEYCLOAK_ADMIN=$KEYCLOAK_ADMIN" \
  "KEYCLOAK_ADMIN_PASSWORD=$KEYCLOAK_ADMIN_PASSWORD" \
  "APP_BASE_URL=$PUBLIC_URL" \
  "KEYCLOAK_BACKEND_CLIENT_ID=orkyo-backend" \
  "KEYCLOAK_BACKEND_CLIENT_SECRET=$KC_BACKEND_SECRET" \
  "KEYCLOAK_PASSWORD_CHECK_CLIENT_ID=orkyo-password-check" \
  "KEYCLOAK_PASSWORD_CHECK_CLIENT_SECRET=$KC_CHECK_SECRET"

write_env redis "VALKEY_PASSWORD=$VALKEY_PASSWORD"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

# ---- CREDENTIALS banner ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_add USERNAME "admin@example.com"
cred_add PASSWORD "ChangeMe-Admin-1"
cred_note "Upstream's first login: Keycloak makes you pick a new password (12+ characters, upper case, digit, special character) at the first sign-in."
cred_add KEYCLOAK_ADMIN_URL "$(cred_url "$KC_PUBLIC")/admin/"
cred_add KEYCLOAK_ADMIN_USER "$KEYCLOAK_ADMIN"
cred_add KEYCLOAK_ADMIN_PASSWORD "$KEYCLOAK_ADMIN_PASSWORD"
cred_note "Secrets are saved in /DATA/AppData/orkyo/data/state/secrets.env. Back up the whole folder: ORKYO_MASTER_ENCRYPTION_KEY there is needed to read your data."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

mkdir -p "$DATA/redis"
chown -R redis:redis "$DATA/redis"

# ---- first-start databases ----
pg_setup /usr/lib/postgresql/16/bin
if pg_is_new; then
  log "first start: creating the databases"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql \
    -c "CREATE ROLE orkyo LOGIN PASSWORD '${POSTGRES_PASSWORD}';" \
    -c "CREATE DATABASE $DB OWNER orkyo;" \
    -c "CREATE DATABASE keycloak OWNER orkyo;"
  pg_stop_local
  log "first start: databases ready (Keycloak and the migrations take a few minutes more)"
fi

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
