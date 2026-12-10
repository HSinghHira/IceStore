#!/bin/sh
# IceStore start script for ezBookkeeping. Runs as root, then becomes user
# 1000, the user upstream's image runs as.
#
#   - EBK_SECURITY_SECRET_KEY: a value set in the app settings wins;
#     otherwise the one in data/icestore/secrets.env, made on the first
#     start. Changing it signs everyone out.
#   - The bind folders ZimaOS makes are root-owned; they are given to 1000.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/ezbookkeeping/data/icestore}
SECRETS=$DATA/secrets.env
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
ensure_secret SECRET_KEY 32
[ -n "${EBK_SECURITY_SECRET_KEY:-}" ] || EBK_SECURITY_SECRET_KEY=$(secret SECRET_KEY)
[ -n "$EBK_SECURITY_SECRET_KEY" ] || { log "could not make the secret key"; exit 1; }
export EBK_SECURITY_SECRET_KEY

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: secret key length ${#EBK_SECURITY_SECRET_KEY}"
  exit 0
fi

for d in /ezbookkeeping/data /ezbookkeeping/storage /ezbookkeeping/log; do
  mkdir -p "$d"
  [ "$(stat -c %u "$d")" = 1000 ] || chown -R 1000:1000 "$d"
done
chown -R 0:0 "$DATA"

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7197"
cred_note "No default login: open the page and sign up. Turn sign-up off afterwards with EBK_USER_ENABLE_REGISTER=false."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/healthz.json &

exec setpriv --reuid=1000 --regid=1000 --clear-groups "$@"
