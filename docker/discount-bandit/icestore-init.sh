#!/bin/sh
# IceStore start script for Discount Bandit. Runs once per start:
#
#   - APP_KEY: set in the app settings wins; otherwise the one in
#     /app/database/sqlite/.icestore-app-key, made on the first start.
#     Changing it later logs everyone out and breaks saved secrets.
#   - APP_URL / ASSET_URL: Discount Bandit loads its pages' files from
#     ASSET_URL. While APP_URL still has [ZIMAOS-IP-ADDRESS], localhost is
#     used and the log says what to do.
#   - APP_TIMEZONE: from TZ unless set.
#   - The SQLite database file is made if it is missing.
# Then upstream's entrypoint (migrations, workers, FrankenPHP on port 80).
set -eu

DB_DIR=${DISCOUNT_DB_DIR:-/app/database/sqlite}
KEY_FILE=$DB_DIR/.icestore-app-key
PORT=7664
log() { echo "[icestore] $*"; }

mkdir -p "$DB_DIR"
if [ -n "${APP_KEY:-}" ]; then
  :
else
  if [ ! -s "$KEY_FILE" ]; then
    old=$(umask); umask 077
    printf 'base64:%s' "$(head -c 32 /dev/urandom | base64 | tr -d '\n')" > "$KEY_FILE.tmp"
    mv "$KEY_FILE.tmp" "$KEY_FILE"
    umask "$old"
    log "first start: made APP_KEY in $KEY_FILE"
  fi
  APP_KEY=$(cat "$KEY_FILE")
fi
export APP_KEY

APP_URL=${APP_URL:-http://[ZIMAOS-IP-ADDRESS]:$PORT}
case $APP_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "APP_URL is still $APP_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$PORT. Until then Discount Bandit only looks right at http://localhost:$PORT."
    APP_URL=$(printf '%s' "$APP_URL" | sed 's/\[ZIMAOS-IP-ADDRESS\]/localhost/') ;;
esac
APP_URL=${APP_URL%/}
[ -n "${ASSET_URL:-}" ] || ASSET_URL=$APP_URL
export APP_URL ASSET_URL

[ -n "${APP_TIMEZONE:-}" ] || APP_TIMEZONE=${TZ:-UTC}
[ -n "${DB_CONNECTION:-}" ] || DB_CONNECTION=sqlite
[ -n "${DB_DATABASE:-}" ] || DB_DATABASE=$DB_DIR/database.sqlite
[ -n "${CRON:-}" ] || CRON="*/5 * * * *"
export APP_TIMEZONE DB_CONNECTION DB_DATABASE CRON
[ "$DB_CONNECTION" != sqlite ] || [ -e "$DB_DATABASE" ] || touch "$DB_DATABASE"

# blank variables from the app settings: Discount Bandit's default
for v in EXCHANGE_RATE_API_KEY THEME_COLOR; do
  eval "val=\${$v:-}"
  [ -n "$val" ] || unset "$v"
done

log "Discount Bandit: open $APP_URL and register; the first account becomes the admin."
exec "$@"
