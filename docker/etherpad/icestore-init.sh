#!/bin/bash
# IceStore start script for Etherpad. Runs as root, then becomes the
# etherpad user upstream's image runs as.
#
#   - var/icestore/secrets.env: the admin password, the SSO client secrets
#     and the OIDC cookie key, made on the first start. A value set in the
#     app settings (ADMIN_PASSWORD, ADMIN_SECRET, USER_SECRET,
#     OIDC_COOKIE_KEY) wins.
#   - Etherpad 3 signs the admin in through its own SSO, which must know the
#     address people use: SSO_ISSUER and the redirect URLs follow PUBLIC_URL.
#     With [ZIMAOS-IP-ADDRESS] still in it, pads work but /admin does not.
#   - Pads are kept in SQLite in var/ unless DB_TYPE is set.
#   - Every blank variable is dropped, so the default is used.
set -euo pipefail

VAR=/opt/etherpad-lite/var
DATA=${ICESTORE_DATA:-$VAR/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret ADMIN_PASSWORD 12
ensure_secret ADMIN_SECRET 24
ensure_secret USER_SECRET 24
ensure_secret OIDC_COOKIE_KEY 32
PASSWORD_SET=${ADMIN_PASSWORD:+1}
for k in ADMIN_PASSWORD ADMIN_SECRET USER_SECRET OIDC_COOKIE_KEY; do
  [ -n "${!k:-}" ] || export "$k=$(secret "$k")"
  [ -n "${!k}" ] || { log "could not make $k"; exit 1; }
done

url=${PUBLIC_URL:-}
case $url in
  ""|*ZIMAOS-IP-ADDRESS*)
    log "PUBLIC_URL is not set: pads work, but the admin page (/admin) needs PUBLIC_URL=http://<your ZimaOS IP>:7203"
    unset PUBLIC_URL; url= ;;
  *)
    url=${url%/}
    export PUBLIC_URL=$url
    export SSO_ISSUER=${SSO_ISSUER:-$url}
    export ADMIN_REDIRECT=${ADMIN_REDIRECT:-$url/admin/}
    export USER_REDIRECT=${USER_REDIRECT:-$url/} ;;
esac
if [ -z "${DB_TYPE:-}" ]; then
  export DB_TYPE=sqlite DB_FILENAME=${DB_FILENAME:-var/etherpad.sq3}
fi

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: url=${url:-<none>} db=$DB_TYPE admin_pass_len=${#ADMIN_PASSWORD}"
  exit 0
fi

find "$VAR" -mindepth 1 -maxdepth 1 ! -name icestore ! -user etherpad -exec chown -R etherpad:etherpad {} +
[ "$(stat -c %U "$VAR")" = etherpad ] || chown etherpad:etherpad "$VAR"

cred_reset
cred_add URL "${url:-http://[ZIMAOS-IP-ADDRESS]:7203}"
cred_add ADMIN "${url:-http://[ZIMAOS-IP-ADDRESS]:7203}/admin/"
cred_add USER "admin"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in ADMIN_PASSWORD)"
else
  cred_add PASSWORD "$ADMIN_PASSWORD"
  cred_note "Also saved in /DATA/AppData/etherpad/var/icestore/secrets.env"
fi
cred_note "Anyone who can open the page can make and edit pads. The admin page needs PUBLIC_URL."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${PORT:-9001}/health" &

exec setpriv --reuid=etherpad --regid=etherpad --init-groups "$@"
