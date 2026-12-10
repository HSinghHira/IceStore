#!/bin/bash
# IceStore start script for Huginn. Runs as root, then runs upstream's
# /scripts/init as upstream's user (1001).
#
#   - /icestore/secrets.env, made on first start (a value set in the app
#     settings wins):
#       APP_SECRET_TOKEN   Rails secret, so sign-ins survive updates
#       DB_PASSWORD        root password of the built-in MySQL
#       ADMIN_PASSWORD     the first admin's password (SEED_PASSWORD)
#       INVITATION_CODE    sign-up code; upstream's default (try-huginn) is
#                          public, so anyone could make an account
#   - /var/lib/mysql and /icestore are handed to user 1001, group 0 (ZimaOS makes
#     bind folders as root).
#   - Every blank variable is dropped, so Huginn's default is used.
set -euo pipefail

DATA=${ICESTORE_DATA:-/icestore}
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. "${AIO_LIB:-/usr/local/lib/icestore/lib.sh}"
command -v openssl >/dev/null 2>&1 || openssl() { od -An -tx1 -N"$3" /dev/urandom | tr -d ' \n'; }

for v in $(compgen -e); do
  [ -n "${!v}" ] || unset "$v" 2>/dev/null || true
done

mkdir -p "$DATA"
(umask 077; touch "$SECRETS")
chmod 600 "$SECRETS"
ensure_secret APP_SECRET_TOKEN 64
ensure_secret DB_PASSWORD 24
ensure_secret ADMIN_PASSWORD 12
ensure_secret INVITATION_CODE 8

export APP_SECRET_TOKEN=${APP_SECRET_TOKEN:-$(secret APP_SECRET_TOKEN)}
export HUGINN_DATABASE_PASSWORD=${HUGINN_DATABASE_PASSWORD:-$(secret DB_PASSWORD)}
export SEED_USERNAME=${SEED_USERNAME:-admin}
PASSWORD_SET=
if [ -n "${SEED_PASSWORD:-}" ]; then PASSWORD_SET=1; else SEED_PASSWORD=$(secret ADMIN_PASSWORD); fi
export SEED_PASSWORD
export INVITATION_CODE=${INVITATION_CODE:-$(secret INVITATION_CODE)}
for v in APP_SECRET_TOKEN HUGINN_DATABASE_PASSWORD SEED_PASSWORD INVITATION_CODE; do
  [ -n "${!v}" ] || { log "could not make $v"; exit 1; }
done

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: admin=$SEED_USERNAME secret_len=${#APP_SECRET_TOKEN} invite=$INVITATION_CODE"
  exit 0
fi

# Upstream runs as user "default" (1001) in group 0.
uid=$(id -u default 2>/dev/null || echo 1001)
mkdir -p /var/lib/mysql
chown "$uid:0" /var/lib/mysql
chown -R "$uid:0" "$DATA"

cred_reset
cred_add URL "$(cred_url "http://[ZIMAOS-IP-ADDRESS]:7190/")"
cred_add USERNAME "$SEED_USERNAME"
if [ -n "$PASSWORD_SET" ]; then
  cred_add PASSWORD "(the one you set in SEED_PASSWORD)"
else
  cred_add PASSWORD "$SEED_PASSWORD"
fi
cred_add INVITATION_CODE "$INVITATION_CODE"
cred_note "The admin is made only on the first start; change the password later in Huginn (Account)."
cred_note "Others sign up with the invitation code. Saved in /DATA/AppData/huginn/icestore/secrets.env"
/usr/local/lib/icestore/credentials.sh "http://127.0.0.1:3000/users/sign_in" &

cd /app
exec setpriv --reuid="$uid" --regid=0 --clear-groups "$@"
