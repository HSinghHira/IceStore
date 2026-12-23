#!/bin/sh
# IceStore start script for Raneto. Runs as root, then runs Raneto as uid
# 1000, as upstream does.
#   - /opt/raneto/content: the Markdown pages, upstream's examples when it
#     has no pages folder yet. /data holds secrets and sessions.
#   - SESSION_SECRET and the editor password (user RANETO_ADMIN_USER,
#     default admin) are made once and kept in /data/secrets.env.
set -eu

DATA=/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA" "$DATA/sessions"
touch "$SECRETS"; chmod 600 "$SECRETS"
C=/opt/raneto/content
mkdir -p "$C"
if [ ! -d "$C/pages" ]; then
  cp -a /opt/raneto-content.dist/. "$C/"
  log "first start: copied the example pages"
fi
ensure_secret SESSION_SECRET 32
ensure_secret ADMIN_PASSWORD 12
export SESSION_SECRET="${SESSION_SECRET:-$(secret SESSION_SECRET)}"
export RANETO_ADMIN_USER="${RANETO_ADMIN_USER:-admin}"
export RANETO_ADMIN_PASSWORD="${RANETO_ADMIN_PASSWORD:-$(secret ADMIN_PASSWORD)}"

chown -R 1000:1000 "$DATA" "$C"

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: pages and secrets ready, stopping"
  exit 0
fi

cred_reset
cred_add URL "http://<your ZimaOS IP>:7440"
cred_add USER "$RANETO_ADMIN_USER"
cred_add PASSWORD "$RANETO_ADMIN_PASSWORD"
cred_note "Sign in to edit pages. Set RANETO_ADMIN_PASSWORD to choose your own."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/ &

chown 1000 "/proc/$$/fd/1" "/proc/$$/fd/2"
exec setpriv --reuid=1000 --regid=1000 --clear-groups docker-entrypoint.sh "$@"
