#!/bin/bash
# IceStore start script for Homebridge. Runs as root on every start:
#
#   - first start: /homebridge/config.json with a new bridge name, id and PIN,
#     and the Homebridge UI on port 7776. An existing config.json is left alone.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/run/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

if [ ! -s /homebridge/config.json ]; then
  mac=$(od -An -N5 -tx1 /dev/urandom | tr -d ' \n' | tr a-f A-F | sed 's/../&:/g; s/:$//')
  pin=$(od -An -N4 -tu4 /dev/urandom | tr -d ' ')
  pin=$(printf '%08d' $((pin % 100000000)) | sed 's/^\(...\)\(..\)\(...\)$/\1-\2-\3/')
  bport=$((51000 + $(od -An -N2 -tu2 /dev/urandom | tr -d ' ') % 900))
  log "first start: writing config.json with the web page on port 7776"
  cat > /homebridge/config.json <<JSON
{
  "bridge": {
    "name": "Homebridge ${mac: -5:2}${mac: -2}",
    "username": "0E:${mac}",
    "port": ${bport},
    "pin": "${pin}"
  },
  "accessories": [],
  "platforms": [
    {
      "name": "Config",
      "port": 7776,
      "platform": "config"
    }
  ]
}
JSON
fi

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7776")"
cred_note "Open the address above and create the admin account. To pair, scan the QR code with the Home app."

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:7776/ &
exec /init
