#!/bin/sh
# IceStore start script for SerpBear. Makes this install's PASSWORD, SECRET
# and APIKEY once and keeps them in /app/data, gives the data folder to the
# nextjs user, then runs upstream's entrypoint (migrations, then the web
# server and the cron job) as that user.
#   - A value set in the app settings is used and saved.
#   - Blank or missing: the saved one is used, or a new one is made.
set -eu

DIR=/app/data
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

# ZimaOS passes settings left empty as empty strings; drop them so the
# defaults apply.
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do
  case $v in
    USER_NAME|PASSWORD|SECRET|APIKEY|SESSION_DURATION|NEXT_PUBLIC_APP_URL|SEARCH_CONSOLE_CLIENT_EMAIL|SEARCH_CONSOLE_PRIVATE_KEY) unset "$v" ;;
  esac
done

mkdir -p "$DIR"
# make_secret NAME BYTES: NAME from the app settings, the saved file, or new.
make_secret() {
  _f="$DIR/.icestore-$(echo "$1" | tr 'A-Z_' 'a-z-')"
  eval "_v=\${$1:-}"
  ( umask 077
    if [ -n "$_v" ]; then
      printf '%s' "$_v" > "$_f.tmp" && mv "$_f.tmp" "$_f"
    elif [ ! -s "$_f" ]; then
      head -c "$2" /dev/urandom | od -An -tx1 | tr -d ' \n' > "$_f.tmp" && mv "$_f.tmp" "$_f"
      log "first start: made $1 ($_f)"
    fi )
  eval "$1=\$(cat \"\$_f\")"
  export "$1"
}
make_secret SECRET 34
make_secret APIKEY 20
make_secret PASSWORD 8
USER_NAME=${USER_NAME:-admin}
SESSION_DURATION=${SESSION_DURATION:-24}
export USER_NAME SESSION_DURATION

chown -R nextjs:nodejs "$DIR"
# Docker hands stdout/stderr to root; let the app user write its logs.
chown nextjs "/proc/$$/fd/1" "/proc/$$/fd/2" || true

cred_reset
cred_add "URL" "http://<your ZimaOS IP>:7017"
cred_add "USER" "$USER_NAME"
cred_add "PASSWORD" "$PASSWORD"
cred_add "API KEY" "$APIKEY"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/ &

exec su-exec nextjs:nodejs "$@"
