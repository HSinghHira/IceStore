#!/bin/sh
# IceStore start script for OpenHabitTracker.
#
#   - The admin password and JWT secret are made once and kept in
#     /app/.OpenHabitTracker/icestore/secrets.env (upstream's defaults are
#     "admin" and a fixed secret).
#   - ADMIN_USERNAME / ADMIN_EMAIL name the admin account.
#   - Every blank variable is dropped, so the default is used.
set -eu

DATA=${ICESTORE_DATA:-/app/.OpenHabitTracker/icestore}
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
ensure_secret ADMIN_PASSWORD 9
ensure_secret JWT_SECRET 32
ADMIN_PASSWORD=${ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}
JWT_SECRET=${JWT_SECRET:-$(secret JWT_SECRET)}
[ -n "$ADMIN_PASSWORD" ] && [ -n "$JWT_SECRET" ] || { log "could not make the secrets"; exit 1; }
ADMIN_USERNAME=${ADMIN_USERNAME:-admin}
ADMIN_EMAIL=${ADMIN_EMAIL:-admin@example.com}
export AppSettings__UserName="$ADMIN_USERNAME"
export AppSettings__Email="$ADMIN_EMAIL"
export AppSettings__Password="$ADMIN_PASSWORD"
export AppSettings__JwtSecret="$JWT_SECRET"

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: admin=$ADMIN_USERNAME pass_len=${#ADMIN_PASSWORD} jwt_len=${#JWT_SECRET}"
  exit 0
fi

cred_reset
cred_add URL "http://[ZIMAOS-IP-ADDRESS]:7244/login"
cred_add User "$ADMIN_USERNAME"
cred_add Password "$ADMIN_PASSWORD"
cred_note "Sign in, then add the other people in your home under the person icon, Accounts."
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:8080/login" &

exec "$@"
