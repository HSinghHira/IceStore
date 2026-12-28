#!/bin/bash
# IceStore start script for Mastodon (the image's entrypoint; runs as root,
# then hands over to linuxserver's /init). Mastodon needs PostgreSQL and
# Redis; this image runs both inside the container (s6 services svc-postgres
# and svc-redis, see the Dockerfile), so it is one app with one folder.
#
#   - Every secret Mastodon needs (SECRET_KEY_BASE, OTP_SECRET, the VAPID
#     key pair, the three ACTIVE_RECORD_ENCRYPTION keys and the database
#     password) is made on first start and kept in
#     /config/.icestore-secrets.env. A value set in the app settings wins.
#   - LOCAL_DOMAIN is your server's domain. Mastodon builds every address
#     from it and it can't change later, so the app waits, saying so, until
#     it is set.
#   - the owner account is made once by init-icestore-admin and shown in a
#     CREDENTIALS box.
set -euo pipefail

SECRETS=/config/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done

case "${LOCAL_DOMAIN:-}" in
  ''|*'['*|*example.com*)
    while :; do
      log "Set LOCAL_DOMAIN in the app settings to your Mastodon domain, like social.example.com, then restart the app."
      sleep 60
    done
    ;;
esac

mkdir -p /config
umask 077
touch "$SECRETS"
ensure_secret SECRET_KEY_BASE 64
ensure_secret OTP_SECRET 64
ensure_secret ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY 16
ensure_secret ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT 16
ensure_secret ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY 16
ensure_secret DB_PASSWORD 24
if ! grep -q '^VAPID_PRIVATE_KEY=' "$SECRETS"; then
  # The Web Push key pair: a P-256 key, raw private (32 bytes) and public
  # (65 bytes) halves in URL-safe base64, as Mastodon's own generator makes.
  k=$(mktemp)
  openssl ecparam -name prime256v1 -genkey -noout -out "$k"
  b64u() { base64 | tr -d '\n' | tr '+/' '-_'; }
  priv=$(openssl ec -in "$k" -outform DER 2>/dev/null | tail -c +8 | head -c 32 | b64u)
  pub=$(openssl ec -in "$k" -pubout -outform DER 2>/dev/null | tail -c 65 | b64u)
  rm -f "$k"
  printf 'VAPID_PRIVATE_KEY=%s\nVAPID_PUBLIC_KEY=%s\n' "$priv" "$pub" >> "$SECRETS"
fi
umask 022
for s in SECRET_KEY_BASE OTP_SECRET ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY \
         ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY \
         VAPID_PRIVATE_KEY VAPID_PUBLIC_KEY; do
  eval "val=\${$s:-}"
  # shellcheck disable=SC2154
  [ -n "$val" ] || val=$(secret "$s")
  export "$s=$val"
done

export DB_HOST=127.0.0.1 DB_PORT=5432 DB_NAME=mastodon DB_USER=mastodon
DB_PASSWORD=$(secret DB_PASSWORD)
export DB_PASSWORD DB_PASS="$DB_PASSWORD"
export REDIS_HOST=127.0.0.1 REDIS_PORT=6379
export LOCAL_DOMAIN

cred_reset
cred_add URL "https://${WEB_DOMAIN:-$LOCAL_DOMAIN}"
cred_note "Point your reverse proxy or tunnel for that domain at port 8542 (https)."
cred_note "Also saved in /DATA/AppData/mastodon/config/.icestore-secrets.env"
CRED_WAIT_SECONDS=1800 /usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/health &

exec /init "$@"
