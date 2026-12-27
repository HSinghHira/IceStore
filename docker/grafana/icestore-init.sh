#!/bin/sh
# IceStore start script for Grafana (the image's entrypoint; runs as root):
#
#   - GF_SECURITY_ADMIN_PASSWORD set in the app settings wins; blank means the
#     one in /var/lib/grafana/.icestore-secrets.env, made on first start.
#     Grafana only uses it when it makes its database, so a password changed
#     later in Grafana stays as you set it.
#   - prints the login in a CREDENTIALS box once Grafana answers.
set -eu

SECRETS=/var/lib/grafana/.icestore-secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p /var/lib/grafana
umask 077
touch "$SECRETS"
if ! grep -q '^ADMIN_PASSWORD=' "$SECRETS"; then
  # No openssl in this image: read /dev/urandom directly.
  echo "ADMIN_PASSWORD=$(head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n')" >> "$SECRETS"
  log "made an admin password"
fi
umask 022
[ -n "${GF_SECURITY_ADMIN_PASSWORD:-}" ] || GF_SECURITY_ADMIN_PASSWORD=$(secret ADMIN_PASSWORD)
export GF_SECURITY_ADMIN_PASSWORD
export GF_SECURITY_ADMIN_USER="${GF_SECURITY_ADMIN_USER:-admin}"

cred_reset
cred_add URL "http://<your ZimaOS IP>:7997"
cred_add USERNAME "$GF_SECURITY_ADMIN_USER"
cred_add PASSWORD "$GF_SECURITY_ADMIN_PASSWORD"
cred_note "This is the password from the first start. If you changed it in Grafana, use yours."
cred_note "Also saved in /DATA/AppData/grafana/data/.icestore-secrets.env"
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:3000/api/health &

exec /run.sh "$@"
