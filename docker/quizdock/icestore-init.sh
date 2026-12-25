#!/bin/bash
# IceStore start script for QuizDock. Runs as root on every start:
#
#   - /data/icestore/secrets.env: ADMIN_TOKEN, made on the first start. A
#     value set in the app settings wins (at least 32 characters, or QuizDock
#     ignores it).
#   - /data is given to the quizdock user: ZimaOS makes it as root, and
#     upstream's start script runs initdb there as quizdock.
#   - Every blank variable is dropped, so the app uses its default.
#   - Then upstream's /usr/local/bin/start.sh runs as quizdock (PostgreSQL,
#     Redis, the migrations, the app).
set -euo pipefail

DATA=/data
STATE=$DATA/icestore
SECRETS=$STATE/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$STATE" "$DATA/media" "$DATA/store"
(umask 077; touch "$SECRETS")

# ---- ADMIN_TOKEN ----
if [ -n "${ADMIN_TOKEN:-}" ]; then
  if [ "${#ADMIN_TOKEN}" -lt 32 ]; then
    log "ADMIN_TOKEN from the app settings is shorter than 32 characters; QuizDock will ignore it"
  fi
else
  ensure_secret ADMIN_TOKEN 24
  [ -n "${NEW_ADMIN_TOKEN:-}" ] && log "made an ADMIN_TOKEN for this install"
  ADMIN_TOKEN=$(secret ADMIN_TOKEN)
  [ -n "$ADMIN_TOKEN" ] || { log "could not make ADMIN_TOKEN"; exit 1; }
fi
export ADMIN_TOKEN

# ---- the data folder belongs to quizdock ----
find "$DATA" ! -user quizdock -exec chown quizdock:quizdock {} +
chmod 700 "$STATE"

# ---- every other blank variable: upstream's default ----
for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "$(cred_url "${APP_PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7595}")"
cred_add "Admin token" "$ADMIN_TOKEN"
cred_note "The setup wizard and the web administration ask for this token."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${PORT:-3000}/health/ready" &

# upstream's programs write to the container's stdout/stderr, which Docker
# hands to root
chown quizdock "/proc/$$/fd/1" "/proc/$$/fd/2"
export HOME=/home/quizdock
cd /app
exec setpriv --reuid=quizdock --regid=quizdock --init-groups "$@"
