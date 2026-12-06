#!/bin/sh
# IceStore start script for Microsoft-Rewards-Script (Debian, root).
#
#   - Settings left blank in ZimaOS are dropped, so upstream's defaults apply.
#   - Upstream's Control API always runs, on 127.0.0.1:3010 only, with a
#     token made on the first start (config/.icestore-api-token). Nobody has
#     to see the token: the IceStore dashboard (dashboard.mjs, port 8080,
#     published as 7145) passes requests on with it.
#   - DASHBOARD_PASSWORD set: used as is. Blank: the password in
#     config/.icestore-password, made on the first start and shown in the
#     CREDENTIALS banner.
#   - Microsoft accounts are added on the dashboard (config/.icestore-
#     accounts.json, handed to each run by accounts-env.cjs); the ACCOUNT_N_*
#     app settings still work when the page has none.
#   - RUN_ON_START only runs when there is an account to run.
#   - Then upstream's entrypoint runs (config.json, cron, first run).
set -eu

APP=/usr/src/microsoft-rewards-script
CONF=$APP/config
TOKEN_FILE=$CONF/.icestore-api-token
PASS_FILE=$CONF/.icestore-password
PORT=7145
log() { echo "[icestore] $*"; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$CONF"

# make_secret FILE COMMAND: run COMMAND once and keep its output in FILE.
# Prints only the secret on stdout (callers capture it with $(...)); the log
# line goes to stderr, or it would become part of the secret.
make_secret() {
  if [ ! -s "$1" ]; then
    ( umask 077; sh -c "$2" > "$1.tmp" )
    mv "$1.tmp" "$1"
    log "first start: made $(basename "$1") in the config folder." >&2
  fi
  cat "$1"
}

API_MODE=true
API_HOST=127.0.0.1
: "${API_PORT:=3010}"
if [ -z "${API_TOKEN:-}" ]; then
  API_TOKEN=$(make_secret "$TOKEN_FILE" "head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n'")
fi
[ -n "$API_TOKEN" ] || { log "could not make the Control API token"; exit 1; }
export API_MODE API_HOST API_PORT API_TOKEN

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh
cred_reset
cred_add URL "http://<your ZimaOS IP>:$PORT"
if [ -z "${DASHBOARD_PASSWORD:-}" ]; then
  DASHBOARD_PASSWORD=$(make_secret "$PASS_FILE" "head -c 24 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | cut -c1-16")
  [ -n "$DASHBOARD_PASSWORD" ] || { log "could not make the dashboard password"; exit 1; }
  cred_add PASSWORD "$DASHBOARD_PASSWORD"
  cred_note "Also in the app's config folder as .icestore-password"
else
  cred_add PASSWORD "(the one you set in DASHBOARD_PASSWORD)"
fi
# Is there an account to run? Asked through Node with the same loader the
# bot uses, so accounts saved on the page count.
if node -r /usr/local/lib/icestore/accounts-env.cjs -e 'process.exit(Object.keys(process.env).some(k => /^ACCOUNT_\d+_EMAIL$/.test(k) && process.env[k] && process.env[k] !== "CHANGEME") ? 0 : 1)'; then
  :
else
  cred_note "Open the page and add your Microsoft account under Microsoft accounts."
  if [ "${RUN_ON_START:-false}" = "true" ]; then
    log "no Microsoft account yet: skipping the run on start. Add one on the dashboard, then press Run now."
    RUN_ON_START=false
    export RUN_ON_START
  fi
fi
/usr/local/lib/icestore/credentials.sh &

# The dashboard, restarted if it ever stops. Only the dashboard gets the
# password.
(
  set +e
  while :; do
    DASHBOARD_PASSWORD="$DASHBOARD_PASSWORD" DASHBOARD_PORT=8080 \
      node /usr/local/lib/icestore/dashboard.mjs
    log "dashboard stopped; starting it again in 3 seconds"
    sleep 3
  done
) &
unset DASHBOARD_PASSWORD

exec /usr/local/bin/entrypoint.sh "$@"
