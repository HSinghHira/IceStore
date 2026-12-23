#!/bin/sh
# IceStore start script for Shlink.
#   - API_KEY: made once in /etc/shlink/data/secrets.env and given to Shlink
#     as INITIAL_API_KEY (it only creates it when there are no keys yet).
#   - PUBLIC_URL (http://host:7435) sets DEFAULT_DOMAIN and IS_HTTPS_ENABLED,
#     so short links point at it. While it still says [ZIMAOS-IP-ADDRESS],
#     the web client uses the host name it was opened with instead.
#   - nginx answers on 8080 (short links, passed to Shlink on 8090; the bare
#     address opens the web app) and serves the web client on 8081. Shlink
#     runs as its own user 1001.
set -eu

DATA=/etc/shlink/data
SECRETS=$DATA/secrets.env
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

mkdir -p "$DATA"
touch "$SECRETS"; chmod 600 "$SECRETS"
ensure_secret API_KEY 16
KEY=$(secret API_KEY)
export INITIAL_API_KEY="$KEY"

PUBLIC_URL=${PUBLIC_URL:-}
case $PUBLIC_URL in
  ""|*ZIMAOS-IP-ADDRESS*)
    [ -n "$PUBLIC_URL" ] && log "PUBLIC_URL still says [ZIMAOS-IP-ADDRESS]; short links use localhost:7435 until you set your ZimaOS IP address."
    export DEFAULT_DOMAIN="${DEFAULT_DOMAIN:-localhost:7435}"
    WEB_URL='http://$host:7435' ;;
  *)
    PUBLIC_URL=${PUBLIC_URL%/}
    export DEFAULT_DOMAIN="${DEFAULT_DOMAIN:-${PUBLIC_URL#*://}}"
    case $PUBLIC_URL in https://*) export IS_HTTPS_ENABLED="${IS_HTTPS_ENABLED:-true}" ;; esac
    WEB_URL=$PUBLIC_URL ;;
esac
export IS_HTTPS_ENABLED="${IS_HTTPS_ENABLED:-false}"

sed -i "s|\"url\":\"[^\"]*\"|\"url\":\"$WEB_URL\"|; s|\"apiKey\":\"[^\"]*\"|\"apiKey\":\"$KEY\"|" /etc/nginx/http.d/default.conf

if [ -n "${DEFAULT_BASE_URL_REDIRECT:-}" ]; then
  : > /etc/nginx/shlink-root.conf
else
  echo 'location = / { return 302 http://$host:7436/; }' > /etc/nginx/shlink-root.conf
fi
export PORT=8090 ADDRESS=127.0.0.1

chown -R 1001:1001 "$DATA"

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: API key and settings ready, stopping"
  exit 0
fi

nginx

cred_reset
cred_add "WEB APP" "http://<your ZimaOS IP>:7436"
cred_add "SHORT LINKS" "${PUBLIC_URL:-http://<your ZimaOS IP>:7435}"
cred_add "API KEY" "$KEY"
cred_note "The web app is already connected with this key."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8090/rest/health &

# Shlink and RoadRunner write to /dev/stdout and /dev/stderr as user 1001.
chown 1001 "/proc/$$/fd/1" "/proc/$$/fd/2"
exec setpriv --reuid=1001 --regid=1001 --clear-groups "$@"
