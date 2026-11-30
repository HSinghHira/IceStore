#!/bin/sh
# IceStore start script for Note Mark. Makes this install's
# AUTH_TOKEN__SECRET once and keeps it in /data, then starts upstream's
# server.
#   - A secret set in the app settings is used and saved.
#   - Blank or missing: the saved one is used, or a new one is made.
set -eu

DATA=${DATA_PATH:-/data}
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
f="$DATA/.icestore-auth-token-secret"
if [ -n "${AUTH_TOKEN__SECRET:-}" ]; then
  (umask 077; printf '%s' "$AUTH_TOKEN__SECRET" > "$f.tmp" && mv "$f.tmp" "$f")
elif [ ! -s "$f" ]; then
  (umask 077; head -c 64 /dev/urandom | base64 | tr -d '\n' > "$f.tmp" && mv "$f.tmp" "$f")
  log "first start: made AUTH_TOKEN__SECRET ($f)"
fi
AUTH_TOKEN__SECRET=$(cat "$f")
export AUTH_TOKEN__SECRET

# PUBLIC_URL must be a full address without a trailing slash.
PUBLIC_URL=${PUBLIC_URL:-http://localhost:7018}
PUBLIC_URL=${PUBLIC_URL%/}
export PUBLIC_URL

# ZimaOS passes settings left empty as empty strings; Note Mark refuses
# some empty values, so drop them and let its defaults apply.
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do
  case $v in
    AUTH_TOKEN__EXPIRY|ENABLE_*|FILE_SIZE_LIMIT|CUSTOM_CSS_PATH|LOGGING__*|OIDC__*) unset "$v" ;;
  esac
done

exec "$@"
