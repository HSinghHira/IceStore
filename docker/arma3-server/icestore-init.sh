#!/bin/sh
# IceStore start script for Arma 3 Server. Runs once per start, as root.
#
#   A config already in /arma3/server/configs is never touched, so your own
#   changes stay. ARMA_ADMIN_PASSWORD blank means the one in
#   /arma3/server/.icestore-secrets.env, made on the first start.
#
# Settings left empty in ZimaOS arrive as empty strings, which count as
# "not set" here. Then upstream's command runs, unchanged.
set -eu

SECRETS=/arma3/server/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$(dirname "$SECRETS")"
umask 077
touch "$SECRETS"

# rnd BYTES: random hex. Read from /dev/urandom, so no openssl is needed.
rnd() { head -c "$1" /dev/urandom | od -An -tx1 | tr -d ' \n'; }

# keep NAME BYTES: the value set in the app settings wins; blank means the one
# saved in $SECRETS, made on the first start. Exports NAME.
keep() {
  eval "_v=\${$1:-}"
  if [ -z "$_v" ]; then
    if ! grep -q "^$1=" "$SECRETS"; then
      echo "$1=$(rnd "$2")" >> "$SECRETS"
      log "first start: made $1 (saved in the data folder)"
    fi
    _v=$(secret "$1")
  fi
  eval "$1=\$_v"
  export "$1"
}
umask 022
keep ARMA_ADMIN_PASSWORD 9
[ -n "${ARMA_CONFIG:-}" ] || ARMA_CONFIG="main.cfg"
export ARMA_CONFIG
case "${STEAM_USER:-}${STEAM_PASSWORD:-}" in
  ""|*"["*"]"*)
    log "Set STEAM_USER and STEAM_PASSWORD in the app settings (a Steam account without Steam Guard), then restart the app."
    sleep 300
    exit 1 ;;
esac
mkdir -p /arma3/server/configs/profiles /arma3/server/mpmissions
if [ ! -s "/arma3/server/configs/$ARMA_CONFIG" ]; then
  cat > "/arma3/server/configs/$ARMA_CONFIG" <<EOF
// Arma 3 server settings, written by IceStore on the first start.
// Edit this file in the Files app, then restart the app.
// Reference: https://community.bistudio.com/wiki/Arma_3:_Server_Config_File
hostname = "Arma 3 on ZimaOS";
password = "";
passwordAdmin = "$ARMA_ADMIN_PASSWORD";
serverCommandPassword = "$ARMA_ADMIN_PASSWORD";
maxPlayers = 32;
persistent = 1;
verifySignatures = 2;
BattlEye = 1;
motd[] = {"Welcome"};
EOF
  log "first start: wrote /arma3/server/configs/$ARMA_CONFIG with its own admin password"
fi
for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done
# launch.py reads these even when they are empty.
export ARMA_PARAMS="${ARMA_PARAMS:-}" ARMA_CDLC="${ARMA_CDLC:-}" MODS_PRESET="${MODS_PRESET:-}"

cred_reset
cred_add SERVER "<your ZimaOS IP>:8401"
cred_add ADMIN_PASSWORD "$ARMA_ADMIN_PASSWORD"
cred_add ADMIN_LOGIN "#login <password> in the game chat"
cred_note "Also saved in /DATA/AppData/arma3-server/server/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh  &

exec "$@"
