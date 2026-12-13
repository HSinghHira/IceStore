#!/bin/sh
# IceStore start script for Activepieces. Makes this install's AP_JWT_SECRET
# once and keeps it in the config folder, then starts upstream's entrypoint
# (which signs the worker's AP_WORKER_TOKEN with it).
#   - A secret set in the app settings is used and saved.
#   - Blank or missing: the saved one is used; else the one Activepieces
#     itself stored in settings.json (older installs); else a new one.
set -eu

CONFIG=${AP_CONFIG_PATH:-/root/.activepieces}
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$CONFIG"
f="$CONFIG/.icestore-jwt-secret"
if [ -n "${AP_JWT_SECRET:-}" ]; then
  (umask 077; printf '%s' "$AP_JWT_SECRET" > "$f.tmp.$$" && mv "$f.tmp.$$" "$f")
elif [ ! -s "$f" ]; then
  old=""
  if [ -s "$CONFIG/settings.json" ]; then
    old=$(node -e 'try{const s=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));process.stdout.write(s.JWT_SECRET||"")}catch(e){}' "$CONFIG/settings.json")
  fi
  if [ -n "$old" ]; then
    (umask 077; printf '%s' "$old" > "$f.tmp.$$" && mv "$f.tmp.$$" "$f")
    log "kept the JWT secret Activepieces stored in settings.json ($f)"
  else
    (umask 077; node -e 'process.stdout.write(require("crypto").randomBytes(32).toString("hex"))' > "$f.tmp.$$" && mv "$f.tmp.$$" "$f")
    log "first start: made AP_JWT_SECRET ($f)"
  fi
fi
AP_JWT_SECRET=$(cat "$f")
export AP_JWT_SECRET

# ZimaOS passes settings left empty as empty strings; drop them so
# Activepieces uses its own defaults.
for v in $(env | sed -n 's/^\(AP_[A-Z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

cd /usr/src/app
exec ./docker-entrypoint.sh "$@"
