#!/bin/sh
# IceStore start script for SeaweedFS. Runs as root, once per start:
#
#   - /data/.icestore/secrets.env: the S3 access key, S3 secret key and the
#     Admin UI password, made on the first start. Values set in the app
#     settings (AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY,
#     WEED_ADMIN_PASSWORD) win over the made ones.
#   - prints them in the CREDENTIALS box once the Admin UI answers.
#
# Then upstream's own entrypoint runs `weed mini -dir=/data` (it fixes the
# ownership of /data and drops to the seaweed user).
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

STATE=/data/.icestore
SECRETS=$STATE/secrets.env
mkdir -p "$STATE"
umask 077
touch "$SECRETS"
ensure_secret S3_ACCESS_KEY 10
ensure_secret S3_SECRET_KEY 20
ensure_secret ADMIN_PASSWORD 9
umask 022

[ -n "${AWS_ACCESS_KEY_ID:-}" ] || AWS_ACCESS_KEY_ID=$(secret S3_ACCESS_KEY)
[ -n "${AWS_SECRET_ACCESS_KEY:-}" ] || AWS_SECRET_ACCESS_KEY=$(secret S3_SECRET_KEY)
[ -n "${WEED_ADMIN_PASSWORD:-}" ] || WEED_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
[ -n "${WEED_ADMIN_USER:-}" ] || WEED_ADMIN_USER=admin
for v in AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY WEED_ADMIN_PASSWORD; do
  eval "val=\${$v}"
  [ -n "$val" ] || { log "could not make $v"; exit 1; }
done
export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY WEED_ADMIN_PASSWORD WEED_ADMIN_USER

# Blank optional settings (ZimaOS passes them as empty strings) mean "default".
for v in S3_BUCKET S3_TABLE_BUCKET WEED_FIPS_MODE; do
  eval "val=\${$v:-}"
  [ -n "$val" ] || unset "$v"
done

[ -z "${AIO_DRY_RUN:-}" ] || exit 0

cred_reset
cred_add "ADMIN UI" "http://<your ZimaOS IP>:7500"
cred_add "ADMIN USER" "$WEED_ADMIN_USER"
cred_add "ADMIN PASSWORD" "$WEED_ADMIN_PASSWORD"
cred_add "S3 ENDPOINT" "http://<your ZimaOS IP>:7501"
cred_add "S3 ACCESS KEY" "$AWS_ACCESS_KEY_ID"
cred_add "S3 SECRET KEY" "$AWS_SECRET_ACCESS_KEY"
cred_note "The S3 keys are set on the first start; change them later in the Admin UI."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:12535/ &

exec /entrypoint.sh "$@"
