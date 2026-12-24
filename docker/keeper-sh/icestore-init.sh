#!/bin/bash
# IceStore start script for Keeper.sh. Runs as root on every start:
#
#   - /icestore/secrets.env: BETTER_AUTH_SECRET and ENCRYPTION_KEY, made on
#     the first start. A value set in the app settings wins.
#   - PUBLIC_URL becomes BETTER_AUTH_URL and a trusted origin. With
#     [ZIMAOS-IP-ADDRESS] still in it, localhost is used and the log says so.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=/icestore
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret BETTER_AUTH_SECRET 32
ensure_secret ENCRYPTION_KEY 32
[ -n "${BETTER_AUTH_SECRET:-}" ] || BETTER_AUTH_SECRET=$(secret BETTER_AUTH_SECRET)
[ -n "$BETTER_AUTH_SECRET" ] || { log "could not make BETTER_AUTH_SECRET"; exit 1; }
export BETTER_AUTH_SECRET
[ -n "${ENCRYPTION_KEY:-}" ] || ENCRYPTION_KEY=$(secret ENCRYPTION_KEY)
[ -n "$ENCRYPTION_KEY" ] || { log "could not make ENCRYPTION_KEY"; exit 1; }
export ENCRYPTION_KEY

# ---- app settings ----
PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7780}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    log "PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7780. Until then Keeper.sh only works at http://localhost:7780."
    PUBLIC_URL=${PUBLIC_URL//"[ZIMAOS-IP-ADDRESS]"/localhost} ;;
esac
PUBLIC_URL=${PUBLIC_URL%/}
export BETTER_AUTH_URL="$PUBLIC_URL" PASSKEY_ORIGIN=${PASSKEY_ORIGIN:-$PUBLIC_URL}
export TRUSTED_ORIGINS="${PUBLIC_URL},http://localhost:7780${TRUSTED_ORIGINS:+,$TRUSTED_ORIGINS}"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done
umask 022

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7780")"
cred_add "ADDRESS" "$PUBLIC_URL"
cred_note "Open the address above and make your account."

/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/ &
exec /init
