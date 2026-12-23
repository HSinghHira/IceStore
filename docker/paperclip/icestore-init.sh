#!/bin/sh
# IceStore start script for Paperclip. Runs as root, once per start:
#
#   - /paperclip/icestore-secrets.env: BETTER_AUTH_SECRET and
#     PAPERCLIP_TOOL_ACTION_SIGNING_SECRET, made on first start. A value set
#     in the app settings wins.
#   - PAPERCLIP_PUBLIC_URL: while it still holds the [ZIMAOS-IP-ADDRESS]
#     placeholder, Paperclip only answers on localhost; the log says so.
#   - blank settings are dropped, so Paperclip uses its defaults.
#
# Then upstream's docker-entrypoint.sh fixes the data folder's owner and
# starts Paperclip as the node user.
set -eu

DATA=${PAPERCLIP_HOME:-/paperclip}
SECRETS=$DATA/icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
ensure_secret BETTER_AUTH_SECRET 32
ensure_secret PAPERCLIP_TOOL_ACTION_SIGNING_SECRET 32
[ -n "${BETTER_AUTH_SECRET:-}" ] || BETTER_AUTH_SECRET=$(secret BETTER_AUTH_SECRET)
[ -n "${PAPERCLIP_TOOL_ACTION_SIGNING_SECRET:-}" ] || \
  PAPERCLIP_TOOL_ACTION_SIGNING_SECRET=$(secret PAPERCLIP_TOOL_ACTION_SIGNING_SECRET)
[ -n "$BETTER_AUTH_SECRET" ] || { log "could not make BETTER_AUTH_SECRET"; exit 1; }
export BETTER_AUTH_SECRET PAPERCLIP_TOOL_ACTION_SIGNING_SECRET
[ -z "${NEW_BETTER_AUTH_SECRET:-}" ] || log "made this install's auth secrets in $SECRETS"

URL=${PAPERCLIP_PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7902}
case $URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PAPERCLIP_PUBLIC_URL is still $URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7902. Until then Paperclip only works at http://localhost:7902."
    URL=http://localhost:7902 ;;
esac
export PAPERCLIP_PUBLIC_URL="$URL"

# Blank settings mean "use Paperclip's default".
for v in OPENAI_API_KEY ANTHROPIC_API_KEY PAPERCLIP_ALLOWED_HOSTNAMES PAPERCLIP_DEPLOYMENT_MODE \
         PAPERCLIP_DEPLOYMENT_EXPOSURE BETTER_AUTH_TRUSTED_ORIGINS; do
  eval "val=\${$v:-}"
  [ -n "$val" ] || unset "$v"
done

cred_reset
cred_add URL "$(cred_url "$URL")"
cred_note "Create your account in the browser, then choose Claim this instance to become the admin."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3100/api/health &

exec docker-entrypoint.sh "$@"
