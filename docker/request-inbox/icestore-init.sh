#!/bin/sh
# IceStore start script for Request Inbox.
#
#   - JWT_SECRET and USER_JTI_SALT: made once on first start and kept in
#     /app/data/.icestore-secrets (back it up with the data). A value set in
#     the app settings wins and is written to the file.
#   - Settings left blank in the app settings fall back to the image's
#     defaults (ZimaOS passes them as empty strings; upstream's entrypoint
#     would hand those to the API as-is).
# Then upstream's /entrypoint.sh starts nginx and the API.
set -eu
log() { echo "[icestore] $*"; }

DATA=/app/data
SECRETS=$DATA/.icestore-secrets
mkdir -p "$DATA"
umask 077
touch "$SECRETS"

keep_secret() {
  name=$1 bytes=$2
  eval "given=\${$name:-}"
  saved=$(sed -n "s/^$name=//p" "$SECRETS" | head -n 1)
  if [ -n "$given" ]; then
    value=$given
  elif [ -n "$saved" ]; then
    value=$saved
  else
    value=$(head -c "$bytes" /dev/urandom | od -An -tx1 | tr -d ' \n')
    log "first start: made this install's $name (kept in $SECRETS)"
  fi
  if [ "$value" != "$saved" ]; then
    grep -v "^$name=" "$SECRETS" > "$SECRETS.tmp" || true
    printf '%s=%s\n' "$name" "$value" >> "$SECRETS.tmp"
    mv "$SECRETS.tmp" "$SECRETS"
  fi
  export "$name=$value"
}
keep_secret JWT_SECRET 32
keep_secret USER_JTI_SALT 12

# Blank values from the app settings mean "use the default".
default() { eval "[ -n \"\${$1:-}\" ] || export $1=\"\$2\""; }
default API_MODE server
default API_HTTP_PORT 8080
default DB_ENGINE badger
default DB_BADGER_PATH /app/data
default GIN_MODE release
default CORS_ALLOW_ORIGINS http://localhost
default ENABLE_PRINT_CONFIG false
default ENABLE_LISTING_PUBLIC_INBOX true
default ENABLE_CALLBACK_URL_VALIDATION false
default ENABLED_MONITORING false
for name in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

exec /entrypoint.sh "$@"
