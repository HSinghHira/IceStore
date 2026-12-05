#!/bin/sh
# IceStore start script for Campfire (runs as root, then as 1000:1000):
#   - SECRET_KEY_BASE, VAPID_PRIVATE_KEY, VAPID_PUBLIC_KEY: values set in the
#     app settings win; otherwise the ones in /rails/storage/.icestore-secrets,
#     made on the first start with upstream's script/admin/generate-secrets.
#   - DISABLE_SSL defaults to true (plain http on port 80 inside); set
#     TLS_DOMAIN instead only if Campfire itself should get a certificate.
#   - Blank settings from ZimaOS are dropped, so upstream's defaults apply.
set -eu

STORE=/rails/storage
SECRETS=$STORE/.icestore-secrets
cd /rails

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v"
done

mkdir -p "$STORE"
[ "$(stat -c %u "$STORE")" = 1000 ] || chown -R 1000:1000 "$STORE"

if [ ! -s "$SECRETS" ]; then
  (umask 077; setpriv --reuid=1000 --regid=1000 --clear-groups script/admin/generate-secrets > "$SECRETS.tmp")
  grep -q '^SECRET_KEY_BASE=.' "$SECRETS.tmp" || { echo "[icestore] could not make the secrets"; exit 1; }
  mv "$SECRETS.tmp" "$SECRETS"
  echo "[icestore] first start: made SECRET_KEY_BASE and the push keys in storage/.icestore-secrets"
fi
chown 1000:1000 "$SECRETS"
[ -n "${SECRET_KEY_BASE:-}" ] || SECRET_KEY_BASE=$(sed -n 's/^SECRET_KEY_BASE=//p' "$SECRETS")
[ -n "${VAPID_PRIVATE_KEY:-}" ] || VAPID_PRIVATE_KEY=$(sed -n 's/^VAPID_PRIVATE_KEY=//p' "$SECRETS")
[ -n "${VAPID_PUBLIC_KEY:-}" ] || VAPID_PUBLIC_KEY=$(sed -n 's/^VAPID_PUBLIC_KEY=//p' "$SECRETS")
export SECRET_KEY_BASE VAPID_PRIVATE_KEY VAPID_PUBLIC_KEY

[ -n "${TLS_DOMAIN:-}" ] || export DISABLE_SSL=${DISABLE_SSL:-true}

# Campfire's processes reopen stdout/stderr; Docker gave them to root.
chown 1000 "/proc/$$/fd/1" "/proc/$$/fd/2"
exec setpriv --reuid=1000 --regid=1000 --clear-groups "$@"
