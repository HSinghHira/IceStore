#!/bin/sh
# IceStore start script for KyYard. Runs as root, then hands over to
# upstream's entrypoint (/app/docker-entrypoint.sh), which gives /data and
# the Docker socket's group to the kyyard user and starts the server.
#
#   - Blank settings: ZimaOS passes a setting left empty as an empty string.
#     Every blank KY_ one is removed so KyYard uses its own default (a blank
#     KY_ADMIN_PASSWORD would stop it). KY_DOCKER_SOCKET is kept: KyYard
#     reads an empty one as "no local Docker" on purpose.
#   - KY_APP_URL: the https address of the reverse proxy in front of KyYard.
#     KyYard refuses to start on plain http unless the address is localhost.
#     While it is blank, the example address or http on another address,
#     KyYard starts on http://localhost:9273 instead and the log says what to
#     set; sign-in then only works through an SSH tunnel to that address.
#   - The CREDENTIALS banner shows the first admin password.
set -eu

DATA=${KY_DATA_DIR:-/data}
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(env | sed -n 's/^\(KY_[A-Z0-9_]*\)=$/\1/p'); do
  [ "$v" = KY_DOCKER_SOCKET ] || unset "$v"
done

FALLBACK=http://localhost:9273
url=${KY_APP_URL:-}
url=${url%/}
case $url in
  "")
    log "KY_APP_URL is not set: set it in the app settings to the https address of your reverse proxy (like Nginx Proxy Manager) pointed at http://<your ZimaOS IP>:7155."
    url=$FALLBACK ;;
  *yard.example.com*)
    log "KY_APP_URL is still the example $url: set it to your own https address (a reverse proxy pointed at http://<your ZimaOS IP>:7155)."
    url=$FALLBACK ;;
  http://localhost|http://localhost:*|http://127.0.0.1|http://127.0.0.1:*) ;;
  http://*)
    log "KY_APP_URL is plain http ($url): KyYard only allows http on localhost. Put an https reverse proxy in front and set KY_APP_URL to its address. Starting on $FALLBACK for now."
    url=$FALLBACK ;;
esac
export KY_APP_URL=$url
case $url in
  https://*)
    [ -n "${KY_TRUSTED_PROXIES:-}" ] || log "KY_TRUSTED_PROXIES is not set: add your reverse proxy's address so KyYard sees each visitor's real address." ;;
  *) unset KY_COOKIE_SECURE ;;
esac

if [ -S /var/run/docker.sock ]; then
  log "Local Docker: /var/run/docker.sock is mounted, so KyYard can see and control every container on this ZimaOS."
else
  log "Local Docker: /var/run/docker.sock is not mounted, so no local containers are shown."
fi

if [ -n "${AIO_DRY_RUN:-}" ]; then
  log "dry run: KY_APP_URL=$KY_APP_URL"
  exit 0
fi

# ---- after start: the CREDENTIALS banner ----
cred_reset
cred_add URL "$(cred_url "$KY_APP_URL")"
cred_add USER admin
(
  health=http://127.0.0.1:${KY_PORT:-9273}/health/ready
  n=0
  until wget -q -O /dev/null -T 5 "$health" 2>/dev/null; do
    n=$((n + 3)); [ "$n" -lt 600 ] || exit 0
    sleep 3
  done
  if [ -s "$DATA/initial-admin-password" ]; then
    cred_add PASSWORD "$(cat "$DATA/initial-admin-password")"
    cred_note "First password, from initial-admin-password in the data folder. KyYard asks for a new one (12+ characters) at the first sign-in; delete that file after."
  elif [ -n "${KY_ADMIN_PASSWORD:-}" ]; then
    cred_add PASSWORD "$KY_ADMIN_PASSWORD"
    cred_note "If you changed it in the app since, use your new one."
  else
    cred_note "Sign in with the admin password you already use."
  fi
  exec /usr/local/lib/icestore/credentials.sh "$health"
) &

exec /app/docker-entrypoint.sh "$@"
