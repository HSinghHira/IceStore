#!/bin/bash
# IceStore start script for Anchr.
#   - ANCHR_SECRET (signs sign-in tokens) comes from the app settings, else
#     from /app/data/secrets.env (made on the first start).
#   - The database is the mongo container of this app (ANCHR_DB_URL).
#   - Uploads live in /app/data/uploads; the folder is given to the user node.
set -eu
SECRETS=/app/data/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p /app/data/uploads
umask 077
touch "$SECRETS"
ensure_secret ANCHR_SECRET 32
umask 022
[ -n "${ANCHR_SECRET:-}" ] || ANCHR_SECRET=$(secret ANCHR_SECRET)
: "${ANCHR_DB_URL:=mongodb://anchr-mongo:27017/anchr}"
[ -n "${ANCHR_PUBLIC_URL:-}" ] || ANCHR_PUBLIC_URL=http://localhost:8489
case "$ANCHR_PUBLIC_URL" in
  *"["*) log "ANCHR_PUBLIC_URL still says [ZIMAOS-IP-ADDRESS]: set it to http://<your ZimaOS IP>:8489 in the app settings, or short links point to a wrong address" ;;
esac
ANCHR_PUBLIC_URL=${ANCHR_PUBLIC_URL%/}
export ANCHR_SECRET ANCHR_DB_URL ANCHR_PUBLIC_URL
chown -R node:node /app/data /var/log/anchr

cred_reset
cred_add URL "$ANCHR_PUBLIC_URL"
cred_note "Sign up on the page with your email and a password; the first account is yours."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/ &

chown node "/proc/$$/fd/1" "/proc/$$/fd/2" || true
exec setpriv --reuid=node --regid=node --init-groups "$@"
