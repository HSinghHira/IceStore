#!/bin/bash
# IceStore start script for Seatsurfing. Runs as root, once per start:
#
#   - /data/secrets.env: the database password and CRYPT_KEY, made on first
#     start (Seatsurfing refuses to start without a 32-character CRYPT_KEY).
#   - /data/jwt: the RSA key pair (PKCS#1, which Seatsurfing reads) for sign-in tokens, made on first start, so
#     people stay signed in across restarts.
#   - INIT_ORG_PASS: blank means the one in /data/.admin_password, made on
#     first start. Seatsurfing only uses it when it makes the first
#     organization, on its very first start.
#   - first start: initdb and the seatsurfing database and role.
#
# Then supervisord runs PostgreSQL and Seatsurfing (svc.sh).
set -euo pipefail

DATA=/data
SECRETS=$DATA/secrets.env
PASS_FILE=$DATA/.admin_password
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA/postgres" "$DATA/jwt"
umask 077
touch "$SECRETS"

# ---- secrets ----
ensure_secret DB_PASS 24
ensure_secret CRYPT_KEY 16          # 16 bytes as hex = 32 characters
PG_PASSWORD=$(openssl rand -hex 24) # superuser; only reachable over the socket
DB_PASS=$(secret DB_PASS)
CRYPT_KEY=$(secret CRYPT_KEY)
if [ ! -s "$DATA/jwt/private.pem" ]; then
  openssl genrsa -traditional -out "$DATA/jwt/private.pem" 2048 2>/dev/null
  openssl rsa -in "$DATA/jwt/private.pem" -pubout -out "$DATA/jwt/public.pem" 2>/dev/null
  log "first start: made the sign-in key pair in /data/jwt."
fi
export DB_PASS CRYPT_KEY
export POSTGRES_URL="postgres://seatsurfing:${DB_PASS}@127.0.0.1:5432/seatsurfing?sslmode=disable"
export JWT_PRIVATE_KEY=$DATA/jwt/private.pem JWT_PUBLIC_KEY=$DATA/jwt/public.pem

# ---- first admin ----
[ -n "${INIT_ORG_USER:-}" ] || INIT_ORG_USER=admin
[ -n "${INIT_ORG_DOMAIN:-}" ] || INIT_ORG_DOMAIN=localhost
PASSWORD_SET=
if [ -n "${INIT_ORG_PASS:-}" ]; then
  PASSWORD_SET=1
elif [ -s "$PASS_FILE" ]; then
  INIT_ORG_PASS=$(cat "$PASS_FILE")
else
  openssl rand -hex 12 > "$PASS_FILE.tmp"
  mv "$PASS_FILE.tmp" "$PASS_FILE"
  INIT_ORG_PASS=$(cat "$PASS_FILE")
  log "first start: made the admin password in /data/.admin_password."
fi
export INIT_ORG_USER INIT_ORG_DOMAIN INIT_ORG_PASS

# ---- your settings: blank means Seatsurfing's default ----
for v in INIT_ORG_NAME INIT_ORG_LANGUAGE PUBLIC_SCHEME PUBLIC_PORT \
         SMTP_HOST SMTP_PORT SMTP_START_TLS SMTP_INSECURE_SKIP_VERIFY SMTP_AUTH \
         SMTP_AUTH_USER SMTP_AUTH_PASS SMTP_AUTH_METHOD MAIL_SENDER_ADDRESS \
         DISABLE_PASSWORD_LOGIN FEATURE_FLAGS CORS_ORIGINS MAX_SESSIONS_PER_USER \
         LOGIN_PROTECTION_MAX_FAILS LOGIN_PROTECTION_BAN_MINUTES \
         DISABLE_VERSION_CHECK DISABLE_ANONYMOUS_USAGE_STATS ALLOW_ORG_DELETE; do
  [ -n "${!v:-}" ] || unset "$v"
done
# Plain http on a home network unless you say otherwise.
export PUBLIC_SCHEME=${PUBLIC_SCHEME:-http}
export PUBLIC_PORT=${PUBLIC_PORT:-7401}
umask 022

# ---- PostgreSQL ----
pg_setup /usr/lib/postgresql/18/bin "$DATA/postgres"
if pg_is_new; then
  log "first start: creating the database"
  pg_initdb --data-checksums
  pg_start_local
  pg_psql -c "CREATE ROLE seatsurfing LOGIN PASSWORD '${DB_PASS}';" \
          -c "CREATE DATABASE seatsurfing OWNER seatsurfing;"
  pg_stop_local
fi

# Seatsurfing runs as the same user as upstream's image.
chown -R 65532:65532 "$DATA/jwt"

# ---- CREDENTIALS banner (docker/_common) ----
cred_reset
cred_add URL "http://<your ZimaOS IP>:7401/ui/login"
# Seatsurfing swaps localhost for seatsurfing.local in the first admin's email.
ADMIN_DOMAIN=$INIT_ORG_DOMAIN
[ "$ADMIN_DOMAIN" != localhost ] || ADMIN_DOMAIN=seatsurfing.local
cred_add EMAIL "${INIT_ORG_USER}@${ADMIN_DOMAIN}"
cred_add PASSWORD "$INIT_ORG_PASS"
[ -n "$PASSWORD_SET" ] || cred_note "Also saved in /DATA/AppData/seatsurfing/data/.admin_password"
cred_note "Only used for the first admin. Change it in your profile after you sign in."

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/bin/supervisord -n -c /etc/supervisor/icestore.conf
