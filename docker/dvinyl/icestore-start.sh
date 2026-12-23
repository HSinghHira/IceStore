#!/bin/sh
# IceStore start script for DVinyl: makes PASSJWT, SESSION_SECRET and
# SETUP_TOKEN on first start (kept in /app/data/icestore-secrets.env),
# prints the setup token, then runs upstream's entrypoint.
set -eu

DATA=/app/data
SECRETS=$DATA/icestore-secrets.env

rand() { node -e "process.stdout.write(require('crypto').randomBytes($1).toString('hex'))"; }

mkdir -p "$DATA" /app/public/uploads
umask 077
touch "$SECRETS"
for k in PASSJWT:32 SESSION_SECRET:32 SETUP_TOKEN:16; do
  name=${k%%:*}; len=${k#*:}
  if ! grep -q "^$name=." "$SECRETS"; then
    sed -i "/^$name=/d" "$SECRETS"
    echo "$name=$(rand "$len")" >> "$SECRETS"
  fi
done
umask 022

# A value you set in the app settings wins over the made one.
[ -n "${PASSJWT:-}" ] || PASSJWT=$(sed -n 's/^PASSJWT=//p' "$SECRETS")
[ -n "${SESSION_SECRET:-}" ] || SESSION_SECRET=$(sed -n 's/^SESSION_SECRET=//p' "$SECRETS")
[ -n "${SETUP_TOKEN:-}" ] || SETUP_TOKEN=$(sed -n 's/^SETUP_TOKEN=//p' "$SECRETS")
export PASSJWT SESSION_SECRET SETUP_TOKEN
for v in PUBLIC_URL PUSH_CONTACT BACKUP_DIR IMAGE_DOWNLOAD_MIN_FREE_MB; do
  eval "val=\${$v:-}"
  [ -n "$val" ] || unset "$v"
done

echo "############### CREDENTIALS ################"
echo "# Open http://<your ZimaOS IP>:7416 and make the first account."
echo "# The setup page asks for this setup token:"
echo "# SETUP TOKEN: $SETUP_TOKEN"
echo "############################################"

[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec docker-entrypoint.sh "$@"
