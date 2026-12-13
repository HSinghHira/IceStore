#!/bin/sh
# IceStore start script for AIOStreams. Runs as root (as upstream does), then
# starts upstream's server with node.
#
#   - /app/data/secrets.env: SECRET_KEY (64 hex characters; encrypts the
#     saved add-on setups, so it must never change) and the admin password,
#     made on first start. A SECRET_KEY set in the app settings wins.
#   - AIOSTREAMS_AUTH: blank means admin:<the made password>, so the
#     dashboard and new setups need a login.
#   - BASE_URL: from PUBLIC_URL. While it still has [ZIMAOS-IP-ADDRESS],
#     http://localhost:7176 is used and the log says what to set.
#   - Every blank variable is dropped, so AIOStreams uses its default
#     (ZimaOS passes settings left empty as empty strings).
set -eu

DATA=${ICESTORE_DATA:-/app/data}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
# No openssl in this image: lib.sh's ensure_secret only needs `rand -hex N`.
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do unset "$v"; done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 600 "$SECRETS"
ensure_secret SECRET_KEY 32
ensure_secret ADMIN_PASSWORD 12
export SECRET_KEY="${SECRET_KEY:-$(secret SECRET_KEY)}"
[ ${#SECRET_KEY} -eq 64 ] || log "SECRET_KEY must be 64 hex characters; AIOStreams will refuse this one."

AUTH_MADE=
if [ -z "${AIOSTREAMS_AUTH:-}" ]; then
  export AIOSTREAMS_AUTH="admin:$(secret ADMIN_PASSWORD)"
  AUTH_MADE=1
fi

url=${PUBLIC_URL:-}
url=${url%/}
case $url in
  ""|*"ZIMAOS-IP-ADDRESS"*)
    log "PUBLIC_URL is not set: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings (or your https address). Until then the install links AIOStreams makes point at localhost and Stremio on other devices can't use them."
    url=http://localhost:7176 ;;
esac
[ -n "${BASE_URL:-}" ] || export BASE_URL=$url
export DATABASE_URI="${DATABASE_URI:-sqlite://./data/db.sqlite}"

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: BASE_URL=$BASE_URL key_len=${#SECRET_KEY} auth_made=${AUTH_MADE:-no}"
  exit 0
fi

cred_reset
cred_add URL "$(cred_url "$BASE_URL")"
if [ -n "$AUTH_MADE" ]; then
  cred_add USER admin
  cred_add PASSWORD "$(secret ADMIN_PASSWORD)"
  cred_note "Sign in to the dashboard (/dashboard) and to make add-on setups. Change it with AIOSTREAMS_AUTH (user:password, comma separated) in the app settings."
else
  cred_add LOGINS "$AIOSTREAMS_AUTH"
  cred_note "user:password, comma separated, as set in AIOSTREAMS_AUTH."
fi
cred_note "Stremio on the web and on phones only installs https add-ons: use your https reverse proxy address in PUBLIC_URL."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:${PORT:-3000}/api/v1/status" &

exec /nodejs/bin/node "$@"
