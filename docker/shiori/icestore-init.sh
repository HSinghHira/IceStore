#!/bin/sh
# IceStore start script for Shiori.
#
#   - SHIORI_HTTP_SECRET_KEY and an admin password made once and kept in
#     /shiori/icestore/secrets.env.
#   - Shiori makes the account shiori / gopher on its first start. Once the
#     server answers, a background job signs in with that and changes the
#     password to the made one (or SHIORI_PASSWORD), once.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/shiori/icestore}
SECRETS=$DATA/secrets.env
FLAG=$DATA/password-set
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 700 "$DATA"
chmod 600 "$SECRETS"
ensure_secret SHIORI_HTTP_SECRET_KEY 32
ensure_secret ADMIN_PASSWORD 12
SHIORI_HTTP_SECRET_KEY=${SHIORI_HTTP_SECRET_KEY:-$(secret SHIORI_HTTP_SECRET_KEY)}
PASSWORD_SET=
if [ -n "${SHIORI_PASSWORD:-}" ]; then PASSWORD_SET=1; else SHIORI_PASSWORD=$(secret ADMIN_PASSWORD); fi
[ -n "$SHIORI_HTTP_SECRET_KEY" ] && [ -n "$SHIORI_PASSWORD" ] || { log "could not make the secrets"; exit 1; }
export SHIORI_HTTP_SECRET_KEY
PORT=${SHIORI_HTTP_PORT:-8080}

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: pass_len=${#SHIORI_PASSWORD} key_len=${#SHIORI_HTTP_SECRET_KEY}"
  exit 0
fi

# Change shiori/gopher to the made password, once. Plain HTTP by hand with
# BusyBox: wget for the sign-in, nc for the PATCH (BusyBox wget has none).
if [ ! -f "$FLAG" ]; then
  (
    base="http://127.0.0.1:$PORT"
    i=0
    until wget -q -O /dev/null -T 5 "$base/system/liveness" 2>/dev/null; do
      i=$((i + 1)); [ "$i" -gt 120 ] && exit 0; sleep 2
    done
    resp=$(wget -q -O - -T 10 --header 'Content-Type: application/json' \
      --post-data '{"username":"shiori","password":"gopher"}' "$base/api/v1/auth/login" 2>/dev/null || true)
    token=$(printf '%s' "$resp" | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')
    if [ -z "$token" ]; then
      log "shiori/gopher no longer signs in; leaving the password as it is"
      touch "$FLAG"; exit 0
    fi
    body=$(printf '{"old_password":"gopher","new_password":"%s"}' "$SHIORI_PASSWORD")
    answer=$(printf 'PATCH /api/v1/auth/account HTTP/1.0\r\nHost: 127.0.0.1\r\nAuthorization: Bearer %s\r\nContent-Type: application/json\r\nContent-Length: %s\r\n\r\n%s' \
      "$token" "${#body}" "$body" | nc -w 10 127.0.0.1 "$PORT" 2>/dev/null | head -n 1)
    case "$answer" in
      *" 200"*) touch "$FLAG"; log "password for shiori set" ;;
      *) log "could not change the shiori password ($answer); it is still gopher" ;;
    esac
  ) &
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7228"
cred_add USER "shiori"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in SHIORI_PASSWORD)"
else
  cred_add PASSWORD "$SHIORI_PASSWORD"
  cred_note "Also saved in /DATA/AppData/shiori/data/icestore/secrets.env"
fi
cred_note "Only set on the first start. Change it later in Shiori's settings."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:$PORT/system/liveness" &

exec "$@"
