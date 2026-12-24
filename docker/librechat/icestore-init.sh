#!/bin/sh
# IceStore start script for LibreChat.
#
#   /data/secrets.env   CREDS_KEY, CREDS_IV, JWT secrets, Meilisearch key
#   /data/mongo         MongoDB data
#   /data/meili         Meilisearch index (rebuilt from MongoDB when needed)
#   /data/uploads, images, logs, skill   LibreChat's own folders
#   /data/librechat.yaml  optional; used when it exists (custom endpoints)
#
# Exports LibreChat's settings with IceStore defaults (blank means default),
# gets the MongoDB chroot ready and starts supervisord.
set -eu
DATA=/data
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/mongo" "$DATA/meili" "$DATA/uploads" "$DATA/images" "$DATA/logs" "$DATA/skill"

# ---- secrets, made once per install ----
SECRETS=$DATA/secrets.env
touch "$SECRETS"; chmod 600 "$SECRETS"
ensure_secret CREDS_KEY_GEN 32
ensure_secret CREDS_IV_GEN 16
ensure_secret JWT_SECRET_GEN 32
ensure_secret JWT_REFRESH_SECRET_GEN 32
ensure_secret MEILI_MASTER_KEY_GEN 24
# A value set in the app settings wins over the generated one.
[ -n "${CREDS_KEY:-}" ] || CREDS_KEY=$(secret CREDS_KEY_GEN)
[ -n "${CREDS_IV:-}" ] || CREDS_IV=$(secret CREDS_IV_GEN)
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(secret JWT_SECRET_GEN)
[ -n "${JWT_REFRESH_SECRET:-}" ] || JWT_REFRESH_SECRET=$(secret JWT_REFRESH_SECRET_GEN)
MEILI_MASTER_KEY=$(secret MEILI_MASTER_KEY_GEN)
export CREDS_KEY CREDS_IV JWT_SECRET JWT_REFRESH_SECRET MEILI_MASTER_KEY

# ---- drop blank settings (ZimaOS passes them as empty strings) ----
for name in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

# ---- settings LibreChat needs, with IceStore defaults ----
PUBLIC_URL=${PUBLIC_URL:-http://localhost:7470}
PUBLIC_URL=${PUBLIC_URL%/}
export HOST=0.0.0.0 PORT=3080 NODE_ENV=production
export MONGO_URI=mongodb://127.0.0.1:27017/LibreChat
export MEILI_HOST=http://127.0.0.1:7700 MEILI_NO_ANALYTICS=true SEARCH=${SEARCH:-true}
export DOMAIN_CLIENT=${DOMAIN_CLIENT:-$PUBLIC_URL} DOMAIN_SERVER=${DOMAIN_SERVER:-$PUBLIC_URL}
# Browsers drop Secure cookies on plain http (other than localhost), which
# signs people out; keep them for https addresses only.
case $PUBLIC_URL in
  https://*) export SESSION_COOKIE_SECURE=${SESSION_COOKIE_SECURE:-true} ;;
  *) export SESSION_COOKIE_SECURE=${SESSION_COOKIE_SECURE:-false} ;;
esac
export ALLOW_EMAIL_LOGIN=${ALLOW_EMAIL_LOGIN:-true}
export ALLOW_REGISTRATION=${ALLOW_REGISTRATION:-true}
export ALLOW_SOCIAL_LOGIN=${ALLOW_SOCIAL_LOGIN:-false}
export ALLOW_SOCIAL_REGISTRATION=${ALLOW_SOCIAL_REGISTRATION:-false}
export ALLOW_PASSWORD_RESET=${ALLOW_PASSWORD_RESET:-false}
export ALLOW_UNVERIFIED_EMAIL_LOGIN=${ALLOW_UNVERIFIED_EMAIL_LOGIN:-true}
export ALLOW_SHARED_LINKS=${ALLOW_SHARED_LINKS:-true}
export ALLOW_SHARED_LINKS_PUBLIC=${ALLOW_SHARED_LINKS_PUBLIC:-false}
# "user_provided": each person types their own key in the chat window.
export OPENAI_API_KEY=${OPENAI_API_KEY:-user_provided}
export ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY:-user_provided}
export GOOGLE_KEY=${GOOGLE_KEY:-user_provided}
export APP_TITLE=${APP_TITLE:-LibreChat}
export NO_INDEX=${NO_INDEX:-true}
export TRUST_PROXY=${TRUST_PROXY:-1}
export DEBUG_LOGGING=${DEBUG_LOGGING:-false}
export CONSOLE_JSON=${CONSOLE_JSON:-false}
export MONGO_CACHE_GB=${MONGO_CACHE_GB:-0.5}
if [ -z "${CONFIG_PATH:-}" ] && [ -f "$DATA/librechat.yaml" ]; then
  export CONFIG_PATH=$DATA/librechat.yaml
  log "using $DATA/librechat.yaml"
fi

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  env | grep -E '^(DOMAIN_|ALLOW_|SESSION_COOKIE|OPENAI_API_KEY|CONFIG_PATH|SEARCH)[A-Z_]*=' | sort
  exit 0
fi

# ---- Meilisearch: its files only fit one version; LibreChat refills the
# ---- index from MongoDB, so a new version starts from an empty index ----
meili_ver=$(/usr/local/bin/meilisearch --version 2>/dev/null | awk '{print $2}')
if [ -d "$DATA/meili/data.ms" ] && [ "$(cat "$DATA/meili/version" 2>/dev/null)" != "$meili_ver" ]; then
  log "Meilisearch changed to $meili_ver: rebuilding the search index"
  rm -rf "$DATA/meili/data.ms"
fi
printf '%s\n' "$meili_ver" > "$DATA/meili/version"

# ---- MongoDB chroot: /proc, /dev, /data/db ----
R=/opt/rootfs/mongo
mkdir -p "$R/proc" "$R/dev" "$R/sys" "$R/tmp" "$R/data/db"
chmod 1777 "$R/tmp"
cat /etc/hosts > "$R/etc/hosts"
[ -f /etc/resolv.conf ] && cat /etc/resolv.conf > "$R/etc/resolv.conf"
if ! { mountpoint -q "$R/proc" || mount -t proc proc "$R/proc"; } 2>/dev/null; then
  log "WARNING: could not mount /proc for MongoDB; the container must run privileged (it is in the IceStore compose file)"
fi
mountpoint -q "$R/dev" 2>/dev/null || mount -o rbind /dev "$R/dev" 2>/dev/null || true
mountpoint -q "$R/sys" 2>/dev/null || mount -o rbind /sys "$R/sys" 2>/dev/null || true
mountpoint -q "$R/data/db" 2>/dev/null || mount -o bind "$DATA/mongo" "$R/data/db"
chown -R 999:999 "$DATA/mongo"
chown -R node:node "$DATA/meili" "$DATA/uploads" "$DATA/images" "$DATA/logs" "$DATA/skill"

if grep -qi avx /proc/cpuinfo 2>/dev/null || [ "$(uname -m)" != x86_64 ]; then :; else
  log "WARNING: this CPU has no AVX. MongoDB 8 needs AVX and will not start, so LibreChat cannot run on this machine."
fi

# ---- CREDENTIALS banner ----
cred_reset
cred_add URL "$(cred_url "$PUBLIC_URL")"
cred_note "Click Sign up and make your account: the first account becomes the admin."
[ "$ALLOW_REGISTRATION" = true ] && cred_note "Then set ALLOW_REGISTRATION=false in the app settings if nobody else should sign up."

log "starting MongoDB, Meilisearch and LibreChat"
exec supervisord -c /etc/supervisor/icestore.conf
