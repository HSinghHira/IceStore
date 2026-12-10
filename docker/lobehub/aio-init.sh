#!/bin/bash
# First thing that runs in the container. Makes secrets, writes each
# service's environment, prepares the chroots, then hands over to supervisord.
set -euo pipefail

DATA=${AIO_DATA:-/data}
ROOTFS=${AIO_ROOTFS:-/opt/rootfs}
META=${AIO_META:-/opt/meta}
RUN=${AIO_RUN:-/run/aio}
HOSTS=${AIO_HOSTS:-/etc/hosts}
NGINX_TPL=${AIO_NGINX_TPL:-/etc/nginx/aio.conf.tpl}
NGINX_OUT=${AIO_NGINX_OUT:-/etc/nginx/aio.conf}
GATEWAY_PORT=8080
S3_BUCKET=lobehub-files

# Shared IceStore helpers (docker/_common/lib.sh): log, ensure_secret, secret,
# cred_add, prep_chroots.
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ---- public address: LobeHub's APP_URL and the S3 address browsers use ----
# Sign-in only accepts this origin, and uploaded files are linked under it,
# so it must be the address people type.
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7156}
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
log "LobeHub works at $PUBLIC_URL (open it at exactly that address)"

# ---- one folder per stateful service under /data ----
STATE=$DATA/state
mkdir -p "$STATE/overrides" "$DATA/postgres" "$DATA/redis" "$DATA/s3"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

# ---- secrets: made once, kept in /data/state/secrets.env forever ----
# KEY_VAULTS_SECRET encrypts the API keys people save; AUTH_SECRET signs
# sessions. Both must never change once used. JWKS_KEY (RS256, made below with
# LobeHub's own Node) signs its internal tokens.
ensure_secret PG_PASSWORD 16
ensure_secret S3_SECRET_KEY 20
if ! grep -q '^KEY_VAULTS_SECRET=' "$SECRETS"; then
  echo "KEY_VAULTS_SECRET=$(openssl rand -base64 32 | tr -d '\n')" >> "$SECRETS"
fi
if ! grep -q '^AUTH_SECRET=' "$SECRETS"; then
  echo "AUTH_SECRET=$(openssl rand -base64 32 | tr -d '\n')" >> "$SECRETS"
fi
PG_PASSWORD=$(secret PG_PASSWORD)
S3_SECRET_KEY=$(secret S3_SECRET_KEY)
S3_ACCESS_KEY=lobehub

# ---- CREDENTIALS banner, printed on every boot once the app answers ----
SHOW_URL=$(cred_url "$PUBLIC_URL")
cred_reset
cred_add URL "$SHOW_URL"
cred_note "Open it and choose Sign up: make your account with an email and a password. Then add your AI provider key (OpenAI, Anthropic, Ollama and others) in Settings."

# ---- hostnames from upstream's docker-compose, all pointed at 127.0.0.1 ----
if ! grep -q 'lobe-postgres' "$HOSTS"; then
  echo "127.0.0.1 postgresql redis rustfs lobe lobe-postgres lobe-redis lobe-rustfs" >> "$HOSTS"
fi

# ---- chroot services: the generic part is prep_chroots (lib.sh) ----
# The image user of a chroot service ("" = root), for its data folder.
image_user() { jq -r '.User // ""' "$META/$1.json" 2>/dev/null || true; }
chown_to_image_user() {
  local d=$1 svc=$2 dir=$3 u ids
  u=$(image_user "$svc"); u=${u%%:*}
  [ -n "$u" ] || u=$4
  if [[ $u =~ ^[0-9]+$ ]]; then ids="$u:$u"
  else ids=$(awk -F: -v x="$u" '$1==x {print $3":"$4; exit}' "$d/etc/passwd" 2>/dev/null || true)
  fi
  [ -n "$ids" ] && chown -R "$ids" "$dir"
  return 0
}
chroot_extra() {
  local d=$1 name=$2
  case $name in
    postgres)
      # The image's PGDATA. Its entrypoint makes the database on first start.
      mkdir -p "$d/var/lib/postgresql/data"
      mountpoint -q "$d/var/lib/postgresql/data" || mount --bind "$DATA/postgres" "$d/var/lib/postgresql/data"
      chown_to_image_user "$d" postgres "$DATA/postgres" postgres
      chmod 700 "$DATA/postgres"
      ;;
    rustfs)
      mkdir -p "$d/data"
      mountpoint -q "$d/data" || mount --bind "$DATA/s3" "$d/data"
      chown_to_image_user "$d" rustfs "$DATA/s3" root
      ;;
  esac
  return 0
}

# ---- gateway: also listen on the PUBLIC_URL port, so services that call
# ---- PUBLIC_URL from inside the container reach the gateway ----
PUBLIC_PORT=""
[[ $hostport == *:* ]] && PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3210 5432 6379 9000 9001 "
if [[ $PUBLIC_PORT =~ ^[0-9]+$ ]] && [ "$PUBLIC_PORT" != "$GATEWAY_PORT" ]; then
  case "$INTERNAL_PORTS" in
    *" $PUBLIC_PORT "*) log "PUBLIC_URL port $PUBLIC_PORT is used inside the container; internal calls to $PUBLIC_URL may fail" ;;
    *) EXTRA_LISTEN="listen $PUBLIC_PORT;"
       log "also listening on $PUBLIC_PORT inside the container so services can reach $PUBLIC_URL" ;;
  esac
fi

# Host is localhost (PUBLIC_URL not set yet): anyone on another address gets
# a note saying what to set, not a sign-in that sends them to localhost.
GUARD_FILE=$(dirname "$NGINX_OUT")/aio-guard.conf
case $host in
  localhost|127.0.0.1)
    cat > "$GUARD_FILE" <<'NGX'
if ($host !~* "^(localhost|127\.0\.0\.1)$") {
    return 503 "LobeHub is not set up for this address yet.\n\nPUBLIC_URL still has no ZimaOS IP in it, so sign-in and uploads would go to localhost.\n\nOpen the LobeHub app settings in ZimaOS, set PUBLIC_URL to http://$host:7156 and save. LobeHub restarts and then works at that address.\n";
}
NGX
    ;;
  *) : > "$GUARD_FILE" ;;
esac
sed_escape() { printf '%s' "$1" | sed -e 's/[\/&]/\\&/g'; }
sed -e "s/@GATEWAY_PORT@/$GATEWAY_PORT/g" -e "s/@EXTRA_LISTEN@/$EXTRA_LISTEN/g" \
    -e "s/@GUARD_FILE@/$(sed_escape "$GUARD_FILE")/g" -e "s/@S3_BUCKET@/$S3_BUCKET/g" \
    "$NGINX_TPL" > "$NGINX_OUT"

if [ "${AIO_DRY_RUN:-}" != 1 ]; then
  prep_chroots
  # JWKS_KEY: an RS256 key set, made the way upstream's setup.sh makes it,
  # with the Node inside the LobeHub image. Kept on one line.
  if ! grep -q '^JWKS_KEY=' "$SECRETS"; then
    jwks=$(chroot "$ROOTFS/lobehub" /bin/node -e 'const c=require("crypto");const {privateKey}=c.generateKeyPairSync("rsa",{modulusLength:2048});console.log(JSON.stringify({keys:[{...privateKey.export({format:"jwk"}),alg:"RS256",kid:c.randomBytes(8).toString("hex"),use:"sig"}]}))')
    [ -n "$jwks" ] && echo "JWKS_KEY=$jwks" >> "$SECRETS"
  fi
fi
JWKS_KEY=$(secret JWKS_KEY)

# ---- one env file per service: /run/aio/<service>.env ----
mkdir -p "$RUN"
umask 077
write_env() { local svc=$1; shift; printf '%s\n' "$@" > "$RUN/$svc.env"; }
pass_env() { env | grep -E "^($2)=." >> "$RUN/$1.env" || true; }
TZV="TZ=${TZ:-UTC}"

write_env postgres "$TZV" \
  "POSTGRES_DB=lobechat" \
  "POSTGRES_PASSWORD=$PG_PASSWORD"

write_env rustfs "$TZV" \
  "RUSTFS_ACCESS_KEY=$S3_ACCESS_KEY" \
  "RUSTFS_SECRET_KEY=$S3_SECRET_KEY" \
  "RUSTFS_VOLUMES=/data" \
  "RUSTFS_ADDRESS=127.0.0.1:9000" \
  "RUSTFS_CONSOLE_ENABLE=false"

write_env s3init \
  "S3_BUCKET=$S3_BUCKET" \
  "S3_ACCESS_KEY_ID=$S3_ACCESS_KEY" \
  "S3_SECRET_ACCESS_KEY=$S3_SECRET_KEY"

# From upstream's docker-compose/deploy, with every service on 127.0.0.1 and
# every secret made above. Browsers reach the bucket through the gateway at
# PUBLIC_URL/<bucket>; LobeHub itself talks to RustFS directly.
write_env lobehub "$TZV" \
  "APP_URL=$PUBLIC_URL" \
  "INTERNAL_APP_URL=http://127.0.0.1:3210" \
  "HOSTNAME=0.0.0.0" \
  "PORT=3210" \
  "KEY_VAULTS_SECRET=$(secret KEY_VAULTS_SECRET)" \
  "AUTH_SECRET=$(secret AUTH_SECRET)" \
  "JWKS_KEY=$JWKS_KEY" \
  "DATABASE_DRIVER=node" \
  "DATABASE_URL=postgresql://postgres:$PG_PASSWORD@127.0.0.1:5432/lobechat" \
  "REDIS_URL=redis://127.0.0.1:6379" \
  "REDIS_PREFIX=lobechat" \
  "REDIS_TLS=0" \
  "S3_ENDPOINT=$PUBLIC_URL" \
  "S3_INTERNAL_ENDPOINT=http://127.0.0.1:9000" \
  "S3_BUCKET=$S3_BUCKET" \
  "S3_ENABLE_PATH_STYLE=1" \
  "S3_ACCESS_KEY=$S3_ACCESS_KEY" \
  "S3_ACCESS_KEY_ID=$S3_ACCESS_KEY" \
  "S3_SECRET_ACCESS_KEY=$S3_SECRET_KEY" \
  "S3_SET_ACL=0" \
  "LLM_VISION_IMAGE_USE_BASE64=1"

# ---- settings: the README variables: list (Apps/lobehub/) ----
# LobeHub reads these itself; blank ones are skipped, so they mean "default".
pass_env lobehub '[A-Z0-9_]+_(API_KEY|MODEL_LIST|PROXY_URL|BASE_URL|ENDPOINT|API_VERSION)|ENABLED_[A-Z0-9_]+'
pass_env lobehub 'AWS_(ACCESS_KEY_ID|SECRET_ACCESS_KEY|REGION)|VERTEXAI_[A-Z_]+|CLOUDFLARE_BASE_URL_OR_ACCOUNT_ID|GITHUB_TOKEN'
pass_env lobehub 'AUTH_(SSO_PROVIDERS|ALLOWED_EMAILS|DISABLE_EMAIL_PASSWORD|EMAIL_VERIFICATION|ENABLE_MAGIC_LINK|TRUSTED_ORIGINS|ADDITIONAL_TRUSTED_ORIGINS|[A-Z0-9]+_(ID|SECRET|ISSUER|AUTHORITY_URL|TENANT_ID))'
pass_env lobehub 'EMAIL_SERVICE_PROVIDER|SMTP_(HOST|PORT|SECURE|USER|PASS|FROM)|RESEND_(API_KEY|FROM)'
pass_env lobehub 'SEARXNG_URL|SEARCH_PROVIDERS|CRAWLER_IMPLS|DEFAULT_AGENT_CONFIG|SYSTEM_AGENT|FEATURE_FLAGS|PROXY_URL|API_KEY_SELECT_MODE|HTTP_PROXY|HTTPS_PROXY'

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

[ -s "$DATA/postgres/PG_VERSION" ] || log "first start: the database is made now; LobeHub then sets up its tables (a few minutes)"

exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
