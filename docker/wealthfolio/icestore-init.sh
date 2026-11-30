#!/bin/sh
# IceStore start script for Wealthfolio. Makes this install's WF_SECRET_KEY
# and sign-in password once and keeps them in /data, turns the password into
# the Argon2id hash Wealthfolio reads (WF_AUTH_PASSWORD_HASH), sets the
# allowed origin from PUBLIC_URL, then runs the server as upstream's user.
#   - A value set in the app settings is used and saved.
#   - Blank or missing: the saved one is used, or a new one is made.
set -eu

DIR=/data
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

# ZimaOS passes settings left empty as empty strings; drop them so the
# defaults apply (Wealthfolio reads some empty values as set).
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do
  case $v in
    WF_*|PUBLIC_URL|WEALTHFOLIO_PASSWORD) unset "$v" ;;
  esac
done

mkdir -p "$DIR"
# keep NAME FILE MAKER: NAME from the app settings, the saved file, or MAKER.
keep() {
  _f="$DIR/$2"
  eval "_v=\${$1:-}"
  ( umask 077
    if [ -n "$_v" ]; then
      printf '%s' "$_v" > "$_f.tmp" && mv "$_f.tmp" "$_f"
    elif [ ! -s "$_f" ]; then
      $3 > "$_f.tmp" && mv "$_f.tmp" "$_f"
      log "first start: made $1 ($_f)"
    fi )
  eval "$1=\$(cat \"\$_f\")"
}
new_key() { head -c 32 /dev/urandom | base64 | tr -d '\n'; }
new_pw() { head -c 9 /dev/urandom | base64 | tr -d '\n/+='; }
keep WF_SECRET_KEY .icestore-secret-key new_key
keep WEALTHFOLIO_PASSWORD .icestore-password new_pw
export WF_SECRET_KEY
unset WF_SECRET_KEY_FILE

# The hash is made again only when the password changes.
hf="$DIR/.icestore-password-hash"
sf="$DIR/.icestore-password-sum"
sum=$(printf '%s' "$WEALTHFOLIO_PASSWORD" | sha256sum | cut -d' ' -f1)
if [ ! -s "$hf" ] || [ "$(cat "$sf" 2>/dev/null)" != "$sum" ]; then
  salt=$(head -c 12 /dev/urandom | base64 | tr -d '\n/+=')
  (umask 077; printf '%s' "$WEALTHFOLIO_PASSWORD" | argon2 "$salt" -id -e > "$hf.tmp" && mv "$hf.tmp" "$hf"; printf '%s' "$sum" > "$sf")
fi
[ -n "${WF_AUTH_PASSWORD_HASH:-}" ] || WF_AUTH_PASSWORD_HASH=$(cat "$hf")
export WF_AUTH_PASSWORD_HASH

PUBLIC_URL=${PUBLIC_URL:-http://localhost:7022}
PUBLIC_URL=${PUBLIC_URL%/}
export WF_CORS_ALLOW_ORIGINS="${WF_CORS_ALLOW_ORIGINS:-$PUBLIC_URL}"
export WF_LISTEN_ADDR="${WF_LISTEN_ADDR:-0.0.0.0:8088}"
export WF_DB_PATH="${WF_DB_PATH:-/data/wealthfolio.db}"

chown -R 1000:1000 "$DIR"
# Docker hands stdout/stderr to root; let the app user write its logs.
chown 1000 "/proc/$$/fd/1" "/proc/$$/fd/2" || true

cred_reset
cred_add "URL" "http://<your ZimaOS IP>:7022"
cred_add "PASSWORD" "$WEALTHFOLIO_PASSWORD"
cred_note "To pick your own, set WEALTHFOLIO_PASSWORD in the app settings."
unset WEALTHFOLIO_PASSWORD
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8088/api/v1/healthz &

exec su-exec 1000:1000 "$@"
