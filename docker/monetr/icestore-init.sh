#!/bin/bash
# IceStore start script for monetr. Runs as root, once per start:
#
#   - /data/secrets.env: the database password, made on first start.
#   - first start: initdb and the monetr database and role.
#   - /etc/monetr (its own volume): monetr's sign-in keys (made by
#     --generate-certificates) and uploaded files.
#
# Then supervisord runs PostgreSQL and monetr (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" /etc/monetr
umask 077
touch "$SECRETS"
ensure_secret DB_PASS 24
PG_PASSWORD=$(openssl rand -hex 24)   # superuser; only reachable over the socket
MONETR_PG_PASSWORD=$(secret DB_PASS)
export MONETR_PG_PASSWORD
umask 022

# ---- your settings: blank means monetr's default ----
for v in MONETR_SERVER_EXTERNAL_URL MONETR_EMAIL_ENABLED MONETR_EMAIL_VERIFICATION_ENABLED \
         MONETR_EMAIL_FORGOT_PASSWORD_ENABLED MONETR_EMAIL_DOMAIN MONETR_EMAIL_SMTP_IDENTITY \
         MONETR_EMAIL_SMTP_USERNAME MONETR_EMAIL_SMTP_PASSWORD MONETR_EMAIL_SMTP_HOST MONETR_EMAIL_SMTP_PORT \
         MONETR_PLAID_CLIENT_ID MONETR_PLAID_CLIENT_SECRET MONETR_PLAID_ENVIRONMENT MONETR_LOG_LEVEL; do
  [ -n "${!v:-}" ] || unset "$v"
done
export MONETR_ALLOW_SIGN_UP=${MONETR_ALLOW_SIGN_UP:-true}
# monetr's sign-up and sign-in pages solve a proof-of-work puzzle with the
# browser's Web Crypto API, which browsers only offer over https or on
# localhost. ZimaOS apps open over plain http by IP, so it is off unless
# monetr has an https address.
case ${MONETR_SERVER_EXTERNAL_URL:-} in
  https://*) d=true ;;
  *) d=false ;;
esac
export MONETR_PROOF_OF_WORK_ENABLED=${MONETR_PROOF_OF_WORK_ENABLED:-$d}

chown -R monetr:monetr /etc/monetr

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/17/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE monetr LOGIN PASSWORD '${MONETR_PG_PASSWORD}';" \
          -c "CREATE DATABASE monetr OWNER monetr;"
  pg_stop_local
fi

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
