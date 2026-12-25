#!/bin/bash
# Karakeep all-in-one: makes secrets, writes each service's environment,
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

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7797}
PUBLIC_URL=${PUBLIC_URL%/}
case $PUBLIC_URL in
  http://*|https://*) ;;
  *) log "PUBLIC_URL must start with http:// or https:// (got: $PUBLIC_URL)"; exit 1 ;;
esac
case $PUBLIC_URL in
  *'[ZIMAOS-IP-ADDRESS]'*) log "PUBLIC_URL still has [ZIMAOS-IP-ADDRESS] in it. Set it to your ZimaOS address, like http://192.168.1.20:7797, in the app settings." ;;
esac
hostport=${PUBLIC_URL#*://}; hostport=${hostport%%/*}

STATE=$DATA/state
mkdir -p $STATE "$DATA/meilisearch" "$DATA/karakeep"
SECRETS=$STATE/secrets.env
touch "$SECRETS"
chmod 600 "$SECRETS"

ensure_secret NEXTAUTH_SECRET 48
ensure_secret MEILI_MASTER_KEY 32
NEXTAUTH_SECRET=$(secret NEXTAUTH_SECRET)
MEILI_MASTER_KEY=$(secret MEILI_MASTER_KEY)

chroot_extra() {
  local d=$1 name=$2 own
  if [ "$name" = meili ]; then
    mkdir -p "$d/meili_data"
    mountpoint -q "$d/meili_data" || mount --bind "$DATA/meilisearch" "$d/meili_data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/meilisearch to $d/meili_data"
  fi
  if [ "$name" = web ]; then
    mkdir -p "$d/data"
    mountpoint -q "$d/data" || mount --bind "$DATA/karakeep" "$d/data" 2>/dev/null \
      || log "WARNING: could not bind $DATA/karakeep to $d/data"
  fi
  return 0
}
prep_chroots

PUBLIC_PORT=${hostport##*:}
EXTRA_LISTEN=""
INTERNAL_PORTS=" 3000 7700 9222 9223 5432 6379 "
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

write_env meili "$TZV" \
  "MEILI_MASTER_KEY=${MEILI_MASTER_KEY}" \
  "MEILI_HTTP_ADDR=127.0.0.1:7700" \
  "MEILI_NO_ANALYTICS=true" \
  "MEILI_ENV=production"
printf '%s\n' '/bin/meilisearch' > "$RUN/meili.argv"

write_env chrome "$TZV"
printf '%s\n' '/usr/local/bin/chrome-entrypoint.sh' '--disable-gpu' '--disable-dev-shm-usage' '--hide-scrollbars' '--disable-blink-features=AutomationControlled' '--window-size=1440,900' > "$RUN/chrome.argv"

write_env web "$TZV" \
  "DATA_DIR=/data" \
  "NEXTAUTH_URL=${PUBLIC_URL}" \
  "NEXTAUTH_SECRET=${NEXTAUTH_SECRET}" \
  "MEILI_ADDR=http://127.0.0.1:7700" \
  "MEILI_MASTER_KEY=${MEILI_MASTER_KEY}" \
  "BROWSER_WEB_URL=http://127.0.0.1:9222" \
  "LOG_LEVEL=${LOG_LEVEL:-info}"
pass_env web 'DISABLE_[A-Z_]+|EMAIL_VERIFICATION_REQUIRED|OAUTH_[A-Z_]+|OPENAI_[A-Z_]+|OLLAMA_[A-Z_]+|INFERENCE_[A-Z_]+|EMBEDDING_[A-Z_]+|CRAWLER_[A-Z_]+|MAX_[A-Z_]+|SMTP_[A-Z_]+|ASSET_STORE_[A-Z0-9_]+|MCP_SERVER_ENABLED|SEMANTIC_SEARCH_ENABLED|DB_WAL_MODE|RATE_LIMITING_ENABLED|OCR_[A-Z_]+'
printf '%s\n' 'sh' '-c' 'cd /db_migrations && node index.js && cd /app/apps/web && exec node server.js' > "$RUN/web.argv"

write_env workers "$TZV" \
  "DATA_DIR=/data" \
  "NEXTAUTH_URL=${PUBLIC_URL}" \
  "NEXTAUTH_SECRET=${NEXTAUTH_SECRET}" \
  "MEILI_ADDR=http://127.0.0.1:7700" \
  "MEILI_MASTER_KEY=${MEILI_MASTER_KEY}" \
  "BROWSER_WEB_URL=http://127.0.0.1:9222" \
  "LOG_LEVEL=${LOG_LEVEL:-info}"
pass_env workers 'DISABLE_[A-Z_]+|EMAIL_VERIFICATION_REQUIRED|OAUTH_[A-Z_]+|OPENAI_[A-Z_]+|OLLAMA_[A-Z_]+|INFERENCE_[A-Z_]+|EMBEDDING_[A-Z_]+|CRAWLER_[A-Z_]+|MAX_[A-Z_]+|SMTP_[A-Z_]+|ASSET_STORE_[A-Z0-9_]+|MCP_SERVER_ENABLED|SEMANTIC_SEARCH_ENABLED|DB_WAL_MODE|RATE_LIMITING_ENABLED|OCR_[A-Z_]+'
echo web > "$RUN/workers.rootfs"
printf '%s\n' 'sh' '-c' 'cd /app/apps/workers && exec node dist/index.js' > "$RUN/workers.argv"

for f in "$STATE"/overrides/*.env; do
  [ -f "$f" ] || continue
  svc=$(basename "$f" .env)
  log "applying your overrides to $svc"
  cat "$f" >> "$RUN/$svc.env"
done

cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Make your account on the first visit; the first account is the admin."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  log "dry run finished"
  exit 0
fi

log "starting meili, chrome, web, workers and the gateway"
exec /usr/bin/supervisord -n -c /etc/supervisor/aio.conf
