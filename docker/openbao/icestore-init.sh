#!/bin/sh
# IceStore start script for OpenBao (the image's entrypoint; runs as root):
#
#   - writes /openbao/data/config.hcl once (integrated raft storage, http listener, UI);
#     edit it afterwards if you like, it is never overwritten
#   - starts the server through upstream's docker-entrypoint.sh
#   - first start: `bao operator init` with one key share, saved (mode 600)
#     in /openbao/data/.icestore-init.txt
#   - every start: unseals with the saved key, unless BAO_AUTO_UNSEAL=false
#   - prints the address and root token in a CREDENTIALS box
set -eu

DATA=/openbao/data
CONF=$DATA/config.hcl
INIT=$DATA/.icestore-init.txt
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/storage"
if [ ! -f "$CONF" ]; then
  cat > "$CONF" <<'HCL'
# Written by IceStore on first start. Edit and restart the app to change it.
ui           = true
api_addr     = "http://127.0.0.1:8200"
cluster_addr = "http://127.0.0.1:8201"

storage "raft" {
  path    = "/openbao/data/storage"
  node_id = "zima"
}

listener "tcp" {
  address     = "0.0.0.0:8200"
  tls_disable = true
}
HCL
  log "wrote $CONF"
fi
chown -R openbao:openbao "$DATA"

export BAO_ADDR=http://127.0.0.1:8200
/usr/local/bin/docker-entrypoint.sh server -config="$CONF" "$@" &
pid=$!
trap 'kill -TERM "$pid" 2>/dev/null' TERM INT

# Wait for the API (bao status: 0 unsealed, 2 sealed, 1 not answering).
i=0
while :; do
  rc=0; bao status >/dev/null 2>&1 || rc=$?
  [ "$rc" -ne 1 ] && break
  kill -0 "$pid" 2>/dev/null || { log "server stopped"; wait "$pid"; exit 1; }
  i=$((i + 1)); [ "$i" -gt 60 ] && { log "server did not answer in 60 s"; break; }
  sleep 1
done

if bao status -format=json 2>/dev/null | grep -q '"initialized": *false'; then
  umask 077
  bao operator init -key-shares=1 -key-threshold=1 > "$INIT.tmp"
  mv "$INIT.tmp" "$INIT"
  umask 022
  log "initialised OpenBao; unseal key and root token saved in $INIT"
fi

KEY=$(sed -n 's/^Unseal Key 1: *//p' "$INIT" 2>/dev/null || true)
TOKEN=$(sed -n 's/^Initial Root Token: *//p' "$INIT" 2>/dev/null || true)
if [ "${BAO_AUTO_UNSEAL:-true}" != "false" ] && [ -n "$KEY" ]; then
  bao operator unseal "$KEY" >/dev/null && log "unsealed"
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7996"
cred_add "SIGN IN" "Token"
cred_add "ROOT TOKEN" "${TOKEN:-see $INIT}"
cred_note "The unseal key and root token are in /DATA/AppData/openbao/data/.icestore-init.txt"
cred_note "Make your own users and policies, then revoke the root token for real use."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8200/v1/sys/health &

wait "$pid"
