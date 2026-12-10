#!/bin/bash
# IceStore start script for AnythingLLM. Runs as root, then starts upstream's
# entrypoint as upstream's user (anythingllm).
#
#   - /app/server/storage/.env: AnythingLLM's settings file (LLM provider,
#     keys, password, its own secrets). Made from upstream's example on the
#     first start; /app/server/.env links to it.
#   - The storage folder is handed to the anythingllm user (ZimaOS makes bind
#     folders as root).
#   - Every blank variable is dropped, so the setting in .env (or the
#     default) is used.
set -euo pipefail
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

STORAGE=${ICESTORE_DATA:-/app/server/storage}
export STORAGE_DIR=/app/server/storage
export SERVER_PORT=${SERVER_PORT:-3001}

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: storage=$STORAGE port=$SERVER_PORT"
  exit 0
fi

mkdir -p "$STORAGE"
if [ ! -f "$STORAGE/.env" ]; then
  if [ -f /app/server/.env ] && [ ! -L /app/server/.env ]; then
    cp /app/server/.env "$STORAGE/.env"
  else
    : > "$STORAGE/.env"
  fi
  log "first start: settings file made at storage/.env"
fi
ln -sfn "$STORAGE/.env" /app/server/.env
chown -h anythingllm:anythingllm /app/server/.env
# Only the top level and the settings file, so a big storage folder starts fast;
# everything below is written by AnythingLLM itself.
chown anythingllm:anythingllm "$STORAGE" "$STORAGE/.env"
find "$STORAGE" -mindepth 1 -maxdepth 1 ! -user anythingllm -exec chown -R anythingllm:anythingllm {} +

cd /app
exec setpriv --reuid=anythingllm --regid=anythingllm --init-groups "$@"
