#!/bin/bash
# IceStore start script for CryptPad. Runs once per start:
#
#   - CPAD_MAIN_DOMAIN still holds [ZIMAOS-IP-ADDRESS]: say what to do, and
#     use localhost so the server still starts.
#   - CPAD_SANDBOX_DOMAIN blank: the main address with port 7608 (the
#     sandbox port published by the IceStore compose file), or :7608 added
#     when the main address has no port. A value you set is kept.
#   - CPAD_INSTALL_OFFICE blank: dropped, as upstream expects.
# Then upstream's entrypoint runs (as root here; the data folders ZimaOS
# makes belong to root).
set -euo pipefail

log() { echo "[icestore] $*"; }

MAIN=${CPAD_MAIN_DOMAIN:-http://[ZIMAOS-IP-ADDRESS]:7607}
case $MAIN in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "CPAD_MAIN_DOMAIN is still $MAIN: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings"
    MAIN=${MAIN//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
MAIN=${MAIN%/}

SANDBOX=${CPAD_SANDBOX_DOMAIN:-}
case $SANDBOX in
  *"[ZIMAOS-IP-ADDRESS]"*) SANDBOX=${SANDBOX//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
if [ -z "$SANDBOX" ]; then
  if [[ $MAIN =~ ^(https?://[^/:]+):[0-9]+$ ]]; then
    SANDBOX="${BASH_REMATCH[1]}:7608"
  else
    SANDBOX="$MAIN:7608"
  fi
fi
SANDBOX=${SANDBOX%/}
[ "$SANDBOX" != "$MAIN" ] || log "CPAD_SANDBOX_DOMAIN must differ from CPAD_MAIN_DOMAIN"
log "main address $MAIN, sandbox address $SANDBOX"
export CPAD_MAIN_DOMAIN=$MAIN CPAD_SANDBOX_DOMAIN=$SANDBOX
[ -n "${CPAD_INSTALL_OFFICE:-}" ] || unset CPAD_INSTALL_OFFICE

[ -z "${AIO_DRY_RUN:-}" ] || { env | grep '^CPAD_'; exit 0; }
cd /cryptpad
exec /bin/bash /cryptpad/docker-entrypoint.sh "$@"
