#!/bin/sh
# IceStore start script for Agent Vault. Makes sure /data/.master_password
# holds the master password in use and hands it to agent-vault in
# AGENT_VAULT_MASTER_PASSWORD (agent-vault unsets it after reading).
#
#   - AGENT_VAULT_MASTER_PASSWORD set (from the app settings): that password
#     is used and written to the file.
#   - blank or missing: the password in the file is used, or a new random one
#     is made on first start.
set -eu

PW_FILE=/data/.master_password
log() { echo "[icestore] $*"; }

mkdir -p /data/.agent-vault
umask 077
if [ -n "${AGENT_VAULT_MASTER_PASSWORD:-}" ]; then
  if [ -s "$PW_FILE" ] && [ "$(cat "$PW_FILE")" != "$AGENT_VAULT_MASTER_PASSWORD" ]; then
    log "AGENT_VAULT_MASTER_PASSWORD differs from the one used before; the old one is saved as .master_password.previous."
    log "If the vault won't unlock, set AGENT_VAULT_MASTER_PASSWORD back to the old one."
    cp "$PW_FILE" "$PW_FILE.previous"
  fi
  printf '%s' "$AGENT_VAULT_MASTER_PASSWORD" > "$PW_FILE.tmp"
  mv "$PW_FILE.tmp" "$PW_FILE"
elif [ ! -s "$PW_FILE" ]; then
  head -c 32 /dev/urandom | base64 | tr -d '\n' > "$PW_FILE.tmp"
  mv "$PW_FILE.tmp" "$PW_FILE"
  log "first start: made this install's master password in the data folder (.master_password). Back it up with the rest of the folder."
fi

AGENT_VAULT_MASTER_PASSWORD="$(cat "$PW_FILE")"
export AGENT_VAULT_MASTER_PASSWORD
exec /usr/local/bin/docker-entrypoint.sh "$@"
