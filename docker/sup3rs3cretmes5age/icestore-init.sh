#!/bin/sh
# IceStore start script for sup3rS3cretMes5age (runs as root).
#
#   /data/vault          Vault's file storage (the messages, encrypted)
#   /data/vault-init.json  the unseal key and root token from the first
#                        start (root only). Back it up with the folder:
#                        without it the stored messages can't be read.
#   /data/service-token  the app's own token, with upstream's
#                        least-privilege policy (deploy/vault-policy.hcl)
#
# Vault starts in the background, is unsealed, and then the app runs as
# upstream's user "supersecret" with VAULT_ADDR and VAULT_TOKEN set.
set -eu

log() { echo "[icestore] $*"; }
DATA=/data
INIT=$DATA/vault-init.json
TOKEN_FILE=$DATA/service-token
export VAULT_ADDR=http://127.0.0.1:8200

mkdir -p "$DATA/vault"
chmod 700 "$DATA" "$DATA/vault"

vault server -config=/etc/icestore/vault.hcl -log-level=warn &
VAULT_PID=$!

# vault status: 0 = unsealed, 2 = sealed, 1 = not answering yet
i=0
while :; do
  rc=0; vault status >/dev/null 2>&1 || rc=$?
  [ "$rc" -ne 1 ] && break
  i=$((i + 1)); [ "$i" -le 60 ] || { log "Vault did not start"; exit 1; }
  kill -0 "$VAULT_PID" 2>/dev/null || { log "Vault stopped"; exit 1; }
  sleep 1
done

if ! vault status -format=json | jq -e '.initialized' >/dev/null; then
  log "first start: setting up Vault"
  umask 077
  vault operator init -key-shares=1 -key-threshold=1 -format=json > "$INIT.tmp"
  mv "$INIT.tmp" "$INIT"
  umask 022
fi
[ -s "$INIT" ] || { log "Vault is set up but $INIT is missing; the messages can't be unsealed"; exit 1; }

if vault status -format=json | jq -e '.sealed' >/dev/null; then
  vault operator unseal "$(jq -r '.unseal_keys_b64[0]' "$INIT")" >/dev/null
fi

ROOT_TOKEN=$(jq -r '.root_token' "$INIT")
if [ ! -s "$TOKEN_FILE" ] || ! VAULT_TOKEN=$(cat "$TOKEN_FILE") vault token lookup >/dev/null 2>&1; then
  log "making the app's Vault token"
  VAULT_TOKEN=$ROOT_TOKEN vault policy write sup3rs3cretmes5age /etc/icestore/vault-policy.hcl >/dev/null
  umask 077
  VAULT_TOKEN=$ROOT_TOKEN vault token create -policy=sup3rs3cretmes5age -period=720h -orphan \
    -field=token > "$TOKEN_FILE.tmp"
  mv "$TOKEN_FILE.tmp" "$TOKEN_FILE"
  umask 022
fi
unset ROOT_TOKEN

export VAULT_TOKEN
VAULT_TOKEN=$(cat "$TOKEN_FILE")
# Empty variables from the app settings mean "use the default".
for v in $(env | sed -n 's/^\(SUPERSECRETMESSAGE_[A-Z_]*\)=$/\1/p'); do unset "$v"; done
[ -n "${SUPERSECRETMESSAGE_HTTP_BINDING_ADDRESS:-}" ] || export SUPERSECRETMESSAGE_HTTP_BINDING_ADDRESS=:8082

# The app runs in the foreground; when it stops, stop Vault too.
cd /opt/supersecret
su-exec supersecret "$@" &
APP_PID=$!
trap 'kill -TERM "$APP_PID" "$VAULT_PID" 2>/dev/null' TERM INT
rc=0; wait "$APP_PID" || rc=$?
kill -TERM "$VAULT_PID" 2>/dev/null || true
wait "$VAULT_PID" 2>/dev/null || true
exit "$rc"
