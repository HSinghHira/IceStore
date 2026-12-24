#!/bin/sh
# IceStore start script for AirBridge. ZimaOS makes the data folder as root,
# but AirBridge runs as the image's node user (uid 1000), as upstream's image
# does. This makes the three folders, gives them to node, prints the
# address in a CREDENTIALS box and starts AirBridge as node.
#
# AirBridge makes its own secrets (the per-boot host secret and the
# self-signed certificate in /data/ssl), so none are made here.
set -eu

DATA=${AIO_DATA:-/data}
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"

# ZimaOS passes a setting someone left empty as an empty string; blank means
# "use the default".
[ -n "${PORT:-}" ] || PORT=7448
[ -n "${HTTPS_PORT:-}" ] || HTTPS_PORT=7449
export PORT HTTPS_PORT
for v in DISABLE_HTTPS DISABLE_MDNS AIRBRIDGE_TRUST_PROXY AIRBRIDGE_MAX_BATCH_ZIP_PATHS; do
  eval "val=\${$v:-}"
  [ -n "$val" ] || unset "$v"
done

: "${AIRBRIDGE_DATA_DIR:=$DATA/config}"
: "${AIRBRIDGE_UPLOADS_DIR:=$DATA/uploads}"
: "${AIRBRIDGE_SSL_DIR:=$DATA/ssl}"
export AIRBRIDGE_DATA_DIR AIRBRIDGE_UPLOADS_DIR AIRBRIDGE_SSL_DIR
# v1.1.0 keeps its self-signed certificate in $HOME/.airbridge_ssl (newer
# versions read AIRBRIDGE_SSL_DIR); keep it in the data folder too.
export HOME=$DATA

cred_reset
cred_add URL "http://<your ZimaOS IP>:$PORT"
if [ "${DISABLE_HTTPS:-}" != 1 ]; then
  cred_add HTTPS "https://<your ZimaOS IP>:$HTTPS_PORT"
  cred_note "The HTTPS address uses a self-signed certificate: accept the warning once."
fi
cred_note "No login. Open the address on any phone or computer on the same network."

if [ "${AIO_DRY_RUN:-}" = 1 ]; then
  env | grep -E '^(PORT|HTTPS_PORT|DISABLE_|AIRBRIDGE_)' | sort
  log "dry run finished"
  exit 0
fi

mkdir -p "$AIRBRIDGE_DATA_DIR" "$AIRBRIDGE_UPLOADS_DIR"
chown node:node "$DATA" "$AIRBRIDGE_DATA_DIR" "$AIRBRIDGE_UPLOADS_DIR"
# Older files (from a copy or a restore) may belong to root.
find "$DATA" ! -user node -exec chown node:node {} + 2>/dev/null || true

/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:$PORT/api/info" &

exec setpriv --reuid=node --regid=node --init-groups -- "$@"
