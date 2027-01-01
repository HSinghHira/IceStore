#!/bin/bash
# Kyoo all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7832}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/postgres" "$DATA/auth" "$DATA/profile_pictures" "$DATA/images" "$DATA/../video" "$DATA/transcoder-cache" "$DATA/transcoder-metadata" "$DATA/../video"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret DB_PASSWORD 24
ensure_secret SCANNER_APIKEY 48
DB_PASSWORD=$(secret DB_PASSWORD)
SCANNER_APIKEY=$(secret SCANNER_APIKEY)

mkdir -p "$DATA/auth" "$DATA/images" "$DATA/profile_pictures" "$DATA/transcoder-metadata" "$DATA/transcoder-cache"
# Auth signs every JWT with this key; without a saved one it makes a new
# key on each start and everyone is signed out.
# It must be a PKCS#1 ("BEGIN RSA PRIVATE KEY") file; auth reads no other kind.
if ! grep -q "BEGIN RSA PRIVATE KEY" "$DATA/auth/rsa.pem" 2>/dev/null; then
  openssl genrsa -traditional -out "$DATA/auth/rsa.pem" 4096 2>/dev/null
  log "made the auth signing key"
fi
chmod 644 "$DATA/auth/rsa.pem"
# Blank means upstream's defaults. GUEST_CLAIMS=none means visitors must sign in.
[ -n "${EXTRA_CLAIMS:-}" ] || EXTRA_CLAIMS='{"permissions": ["core.read", "core.play"], "verified": false}'
[ -n "${GUEST_CLAIMS:-}" ] || GUEST_CLAIMS='{"permissions": ["core.read"], "verified": true}'
[ "$GUEST_CLAIMS" != none ] || GUEST_CLAIMS=""
SCANNER_CLAIMS='{"permissions": ["core.read", "core.write"]}'
FIRST_USER_CLAIMS='{"permissions": ["users.read", "users.write", "users.delete", "apikeys.read", "apikeys.write", "core.read", "core.write", "core.play", "scanner.trigger", "scanner.guess", "scanner.search", "scanner.add"], "verified": true}'
export EXTRA_CLAIMS GUEST_CLAIMS

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = auth ]; then
    mkdir -p "$d/keys"
    mountpoint -q "$d/keys" || mount --bind "$DATA/auth" "$d/keys" 2>/dev/null \
      || log "WARNING: could not bind $DATA/auth to $d/keys"
    mkdir -p "$d/profile_pictures"
    mountpoint -q "$d/profile_pictures" || mount --bind "$DATA/profile_pictures" "$d/profile_pictures" 2>/dev/null \
      || log "WARNING: could not bind $DATA/profile_pictures to $d/profile_pictures"
  fi
  if [ "$name" = api ]; then
    mkdir -p "$d/images"
    mountpoint -q "$d/images" || mount --bind "$DATA/images" "$d/images" 2>/dev/null \
      || log "WARNING: could not bind $DATA/images to $d/images"
  fi
  if [ "$name" = transcoder ]; then
    mkdir -p "$d/video"
    mountpoint -q "$d/video" || mount --bind "$DATA/../video" "$d/video" 2>/dev/null \
      || log "WARNING: could not bind $DATA/../video to $d/video"
    mkdir -p "$d/cache"
    mountpoint -q "$d/cache" || mount --bind "$DATA/transcoder-cache" "$d/cache" 2>/dev/null \
      || log "WARNING: could not bind $DATA/transcoder-cache to $d/cache"
    mkdir -p "$d/metadata"
    mountpoint -q "$d/metadata" || mount --bind "$DATA/transcoder-metadata" "$d/metadata" 2>/dev/null \
      || log "WARNING: could not bind $DATA/transcoder-metadata to $d/metadata"
  fi
  if [ "$name" = scanner ]; then
    mkdir -p "$d/video"
    mountpoint -q "$d/video" || mount --bind "$DATA/../video" "$d/video" 2>/dev/null \
      || log "WARNING: could not bind $DATA/../video to $d/video"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3567 4389 4568 7666 5432 6379 "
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

write_env auth "$TZV" \
  "PUBLIC_URL=${PUBLIC_URL}" \
  "RSA_PRIVATE_KEY_PATH=/keys/rsa.pem" \
  "PROFILE_PICTURE_PATH=/profile_pictures" \
  "FIRST_USER_CLAIMS=${FIRST_USER_CLAIMS}" \
  "PROTECTED_CLAIMS=permissions,verified" \
  "KEIBI_APIKEY_SCANNER=${SCANNER_APIKEY}" \
  "KEIBI_APIKEY_SCANNER_CLAIMS=${SCANNER_CLAIMS}" \
  "PGUSER=kyoo" \
  "PGPASSWORD=${DB_PASSWORD}" \
  "PGDATABASE=kyoo" \
  "PGHOST=127.0.0.1" \
  "PGPORT=5432"
pass_env auth 'EXTRA_CLAIMS|GUEST_CLAIMS|DISABLE_REGISTRATION|EXTRA_OIDC_REDIRECT_URLS|OIDC_[A-Z0-9]+_[A-Z]+'

write_env api "$TZV" \
  "NODE_ENV=production" \
  "JWT_ISSUER=${PUBLIC_URL}" \
  "IMAGES_PATH=/images" \
  "AUTH_SERVER=http://127.0.0.1:4568" \
  "TRANSCODER_SERVER=http://127.0.0.1:7666" \
  "PGUSER=kyoo" \
  "PGPASSWORD=${DB_PASSWORD}" \
  "PGDATABASE=kyoo" \
  "PGHOST=127.0.0.1" \
  "PGPORT=5432"

write_env transcoder "$TZV" \
  "JWKS_URL=http://127.0.0.1:4568/.well-known/jwks.json" \
  "GOCODER_SAFE_PATH=/video" \
  "GOCODER_CACHE_ROOT=/cache" \
  "GOCODER_METADATA_ROOT=/metadata" \
  "PGUSER=kyoo" \
  "PGPASSWORD=${DB_PASSWORD}" \
  "PGDATABASE=kyoo" \
  "PGHOST=127.0.0.1" \
  "PGPORT=5432"
pass_env transcoder 'GOCODER_PRESET|GOCODER_DOWNLOAD_CONCURRENCY'

write_env scanner "$TZV" \
  "KYOO_URL=http://127.0.0.1:8080/api" \
  "KYOO_APIKEY=${SCANNER_APIKEY}" \
  "AUTH_SERVER=http://127.0.0.1:4568" \
  "JWKS_URL=http://127.0.0.1:4568/.well-known/jwks.json" \
  "JWT_ISSUER=${PUBLIC_URL}" \
  "SCANNER_LIBRARY_ROOT=/video" \
  "PGUSER=kyoo" \
  "PGPASSWORD=${DB_PASSWORD}" \
  "PGDATABASE=kyoo" \
  "PGHOST=127.0.0.1" \
  "PGPORT=5432"
pass_env scanner 'LIBRARY_IGNORE_PATTERN|THEMOVIEDB_API_ACCESS_TOKEN|TVDB_APIKEY|TVDB_PIN'

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Make an account in the app; the first account is the admin."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

pg_setup /usr/lib/postgresql/18/bin
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb
fi
pg_start_local
pg_psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='kyoo'" | grep -q 1 \
  || pg_psql -c "CREATE ROLE kyoo LOGIN PASSWORD '${DB_PASSWORD}';"
pg_psql -c "ALTER ROLE kyoo PASSWORD '${DB_PASSWORD}';"
pg_psql -tAc "SELECT 1 FROM pg_database WHERE datname='kyoo'" | grep -q 1 \
  || pg_psql -c "CREATE DATABASE kyoo OWNER kyoo;"
pg_stop_local


log "starting PostgreSQL, auth, api, transcoder, scanner and the gateway"
# The env files above are private; the services get the usual umask back.
umask 022
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
