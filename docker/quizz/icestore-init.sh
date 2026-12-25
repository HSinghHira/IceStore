#!/bin/bash
# IceStore start script for Quizz. Runs on every start:
#
#   - /data/icestore/secrets.env: JWT_SECRET and ADMIN_PASSWORD, made on the
#     first start. A value set in the app settings wins.
#   - Upstream seeds the super-admin from ADMIN_PASSWORD on its first start
#     and also accepts it as a login on every start.
#   - Every blank variable is dropped, so the app uses its default.
set -euo pipefail

DATA=${DATA_DIR:-/data}
STATE=$DATA/icestore
SECRETS=$STATE/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$STATE" "$DATA/avatars"
chmod 700 "$STATE"
(umask 077; touch "$SECRETS")

ensure_secret JWT_SECRET 32
ensure_secret ADMIN_PASSWORD 12
[ -n "${NEW_JWT_SECRET:-}" ] && log "made a JWT_SECRET for this install"
[ -n "${JWT_SECRET:-}" ] || JWT_SECRET=$(secret JWT_SECRET)
[ -n "${ADMIN_PASSWORD:-}" ] || ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
[ "${#JWT_SECRET}" -ge 32 ] || { log "JWT_SECRET must be at least 32 characters"; exit 1; }
[ -n "$ADMIN_PASSWORD" ] || { log "could not make ADMIN_PASSWORD"; exit 1; }
export JWT_SECRET ADMIN_PASSWORD
export ADMIN_USERNAME=${ADMIN_USERNAME:-admin}

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7597}/admin")"
cred_add Username "$ADMIN_USERNAME"
cred_add Password "$ADMIN_PASSWORD"
cred_note "Players join at /play or with the QR code in the lobby."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/api/public &

exec "$@"
