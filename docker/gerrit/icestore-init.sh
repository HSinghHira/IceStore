#!/bin/bash
# IceStore start script for Gerrit. Runs as root, once per start, then runs
# upstream's entrypoint ("$@") as the gerrit user.
#
#   - etc/ empty (a new install): copy upstream's etc/ from the image, so
#     Gerrit starts with its out-of-the-box gerrit.config.
#   - git, index, cache, db, etc, data, logs: owned by gerrit (ZimaOS makes
#     the bind folders as root).
#   - CANONICAL_WEB_URL: while it still has [ZIMAOS-IP-ADDRESS], localhost
#     is used and the log says what to do.
#   - sshd.advertisedAddress: the host of CANONICAL_WEB_URL and port 7663,
#     so clone commands show the published SSH port. GERRIT_SSH_ADDRESS in
#     the app settings wins.
set -euo pipefail

SITE=${GERRIT_SITE:-/var/gerrit}
WEB_PORT=7662
SSH_PORT=7663
log() { echo "[icestore] $*"; }

mkdir -p "$SITE"/{git,index,cache,db,etc,data,logs}
if [ ! -s "$SITE/etc/gerrit.config" ] && [ -d "$SITE/etc.dist" ]; then
  cp -a "$SITE/etc.dist/." "$SITE/etc/"
  log "first start: copied upstream's gerrit.config into etc/"
fi
if id gerrit >/dev/null 2>&1; then
  for d in git index cache db etc data logs; do
    [ "$(stat -c %U "$SITE/$d")" = gerrit ] || chown -R gerrit:gerrit "$SITE/$d"
  done
fi

CANONICAL_WEB_URL=${CANONICAL_WEB_URL:-http://[ZIMAOS-IP-ADDRESS]:$WEB_PORT/}
case $CANONICAL_WEB_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "CANONICAL_WEB_URL is still $CANONICAL_WEB_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:$WEB_PORT/. Until then Gerrit only works at http://localhost:$WEB_PORT/."
    CANONICAL_WEB_URL=${CANONICAL_WEB_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
case $CANONICAL_WEB_URL in */) ;; *) CANONICAL_WEB_URL="$CANONICAL_WEB_URL/" ;; esac
export CANONICAL_WEB_URL

host=${CANONICAL_WEB_URL#*://}
host=${host%%/*}
host=${host%:*}
SSH_ADDRESS=${GERRIT_SSH_ADDRESS:-$host:$SSH_PORT}
[ -n "${HTTPD_LISTEN_URL:-}" ] || unset HTTPD_LISTEN_URL

if [ -n "${AIO_DRY_RUN:-}" ]; then
  echo "CANONICAL_WEB_URL=$CANONICAL_WEB_URL SSH_ADDRESS=$SSH_ADDRESS"
  exit 0
fi

# gerrit.config exists from the first start on (upstream's copy); Gerrit's
# init keeps keys it doesn't know about.
setpriv --reuid=gerrit --regid=gerrit --init-groups \
  git config -f "$SITE/etc/gerrit.config" sshd.advertisedAddress "$SSH_ADDRESS"

log "Gerrit: open $CANONICAL_WEB_URL (SSH: ssh://<user>@$SSH_ADDRESS). The first start takes a few minutes."
export HOME=$SITE
exec setpriv --reuid=gerrit --regid=gerrit --init-groups "$@"
