#!/bin/sh
# IceStore start script for Segment Stremio Addon. Runs as root (as upstream
# does), then starts upstream's server.
#
#   - /data/state/secrets.env: HASH_API_SEED, made on first start. A seed set
#     in the app settings wins. The add-on derives its URL key from it.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/data/state}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do unset "$v"; done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 600 "$SECRETS"
ensure_secret HASH_API_SEED 24
[ -n "${HASH_API_SEED:-}" ] || HASH_API_SEED=$(secret HASH_API_SEED)
export HASH_API_SEED
[ -n "$HASH_API_SEED" ] || { log "could not make HASH_API_SEED"; exit 1; }
# Upstream guesses https for every address but localhost; a home server is
# reached over plain http unless you set SCHEME=https behind a proxy.
export SCHEME=${SCHEME:-http}
mkdir -p "${CACHE_DIR:-/data/cache}"

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: seed_len=${#HASH_API_SEED} scheme=$SCHEME"
  exit 0
fi

cd /app
cred_reset
cred_add SETUP_PAGE "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7188/")"
cred_note "The setup page shows the add-on's manifest URL with this install's key in it."
cred_note "Install it in Stremio from there. Keep that URL private: it opens your library."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${PORT:-7000}/health" &

exec "$@"
