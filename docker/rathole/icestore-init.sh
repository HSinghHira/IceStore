#!/bin/sh
# IceStore start script for rathole (server). Runs once per start:
#   - first start: writes /data/server.toml with the control port 8431 and two
#     services (service1 on 8432, service2 on 8433) that share one token.
#     RATHOLE_TOKEN set in the app settings is used for it, else a new random
#     one. The file is never rewritten after that, so your edits stay.
#   - prints the token in the CREDENTIALS box, then runs `rathole --server`.
set -eu

DATA=/data
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
CONF=$DATA/server.toml
if [ ! -s "$CONF" ]; then
  umask 077
  token=${RATHOLE_TOKEN:-}
  [ -n "$token" ] || token=$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n')
  cat > "$CONF.tmp" <<EOF
# rathole server settings, written by IceStore on the first start.
# Add a [server.services.<name>] block per service and publish its port in
# the app settings. rathole reloads this file by itself when it changes.
[server]
bind_addr = "0.0.0.0:8431"
default_token = "$token"

[server.services.service1]
bind_addr = "0.0.0.0:8432"

[server.services.service2]
bind_addr = "0.0.0.0:8433"
EOF
  mv "$CONF.tmp" "$CONF"
  log "first start: wrote server.toml with a new token (edit it in the Files app to add services)"
  umask 022
fi
token=$(sed -n 's/^default_token *= *"\(.*\)"/\1/p' "$CONF" | head -n 1)

cred_reset
cred_add "CONTROL PORT" "<your ZimaOS IP>:8431"
cred_add TOKEN "${token:-see server.toml}"
cred_note "Clients use this address and token, with services named service1 (port 8432) and service2 (port 8433)."
CRED_DELAY=5 /usr/local/lib/icestore/credentials.sh &

cd /app
exec ./rathole --server "$CONF" "$@"
