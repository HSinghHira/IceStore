#!/bin/sh
# IceStore start script for Vendure.
#   - /data/.env: COOKIE_SECRET and SUPERADMIN_PASSWORD, made on the first
#     start (the project creator ships superadmin/superadmin). The password
#     is only used when the database is first made; change it later in the
#     dashboard. Values set in the app settings win.
#   - /data/static: product images, email templates and saved emails, copied
#     from the project on the first start.
set -eu
mkdir -p /data
if [ ! -d /data/static ]; then
  echo "[icestore] first start: copying the email templates into the data folder"
  cp -a /usr/src/static-default /data/static
fi
if [ ! -f /data/.env ]; then
  umask 077
  cat > /data/.env <<ENV
# Written by IceStore on the first start; unique to this install.
COOKIE_SECRET=$(openssl rand -hex 24)
SUPERADMIN_USERNAME=superadmin
SUPERADMIN_PASSWORD=Ice-$(openssl rand -hex 9)
ENV
  umask 022
  echo "[icestore] first start: made the superadmin password (saved in the data folder)"
fi
while IFS='=' read -r k v; do
  case "$k" in ''|\#*) continue ;; esac
  eval "cur=\${$k:-}"
  [ -n "$cur" ] || export "$k=$v"
done < /data/.env
ln -sfn /data/.env /usr/src/app/.env
[ -n "${VENDURE_SERVER_PORT:-}" ] || export VENDURE_SERVER_PORT=3000
echo "############################################"
echo "############### CREDENTIALS ################"
echo "############################################"
echo "# URL:      http://<your ZimaOS IP>:8482/dashboard"
echo "# USER:     ${SUPERADMIN_USERNAME}"
echo "# PASSWORD: ${SUPERADMIN_PASSWORD}"
echo "############################################"
echo "# Also saved in /DATA/AppData/vendure/data/.env"
echo "############################################"
exec "$@"
