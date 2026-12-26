#!/bin/sh
# IceStore start script for 015. Runs as root on every start:
#
#   - /data/config.yaml: written on first start from upstream's
#     config.example.yaml, with a download secret, password salt and session
#     salt made for this install, uploads in /data/uploads and Redis inside
#     the container. Edit it to change the site title, the About page or
#     email; the backend reloads it by itself. Both upstream programs read
#     it (the backend from /app, the worker from /).
#   - site.url (the start of every share link and QR code) comes from
#     PUBLIC_URL on every start. While it still has [ZIMAOS-IP-ADDRESS],
#     localhost is used and the log says what to do.
#   - every upstream setting can also be given as a variable, named after
#     its place in config.yaml (UPLOAD_MAXIMUM, SHARE_DOWNLOAD_WINDOW, ...);
#     blank ones are dropped so config.yaml wins.
set -eu

DATA=/data
CONF=$DATA/config.yaml
mkdir -p "$DATA/uploads" "$DATA/redis"
chown redis:redis "$DATA/redis"

rand() { openssl rand -hex 32; }
if [ ! -s "$CONF" ]; then
  umask 077
  cat > "$CONF" <<YAML
# 015 settings, made by IceStore on first start (upstream's
# config.example.yaml lists every one). The secrets below are this
# install's own: keep them, or shared links and passwords stop working.
share:
    download_secret: $(rand)
    download_window: 12
    password_salt: $(rand)
    session_salt: $(rand)

upload:
    path: /data/uploads
    maximum: 100GiB

redis:
    url: redis://127.0.0.1:6379/0

features:
    file-share:
        enabled: true
    text-share:
        enabled: true
    file-image-convert:
        enabled: true

site:
    # Set from PUBLIC_URL on every start (the SITE_URL variable wins).
    url: 'http://localhost:7491'
    title:
        'en': '015'
    desc:
        'en': 'Temporary file and text sharing.'
    icon: '/logo.webp'
    enable_bg: false

about:
    content:
        'en': |
            ### 015

            Temporary file and text sharing on this server.
YAML
  umask 022
  echo "[icestore] first start: wrote $CONF with this install's secrets"
fi
ln -sfn "$CONF" /app/config.yaml
ln -sfn "$CONF" /config.yaml

PUBLIC_URL=${PUBLIC_URL:-http://[ZIMAOS-IP-ADDRESS]:7491}
case $PUBLIC_URL in
  *"[ZIMAOS-IP-ADDRESS]"*)
    echo "[icestore] PUBLIC_URL is still $PUBLIC_URL: replace [ZIMAOS-IP-ADDRESS] with your ZimaOS IP in the app settings, like http://192.168.1.20:7491. Until then share links start with localhost and only work on this machine."
    PUBLIC_URL=$(printf '%s' "$PUBLIC_URL" | sed 's/\[ZIMAOS-IP-ADDRESS\]/localhost/') ;;
esac
export SITE_URL="${SITE_URL:-${PUBLIC_URL%/}}"

# Caddy's defaults trust Cloudflare and a Docker network; inside ZimaOS
# nothing sits in front, so trust no proxy unless told to.
: "${TRUSTED_PROXY_IPS:=127.0.0.1/32}"
: "${CLIENT_IP_HEADERS:=X-Forwarded-For}"
export TRUSTED_PROXY_IPS CLIENT_IP_HEADERS

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do unset "$v"; done

exec "$@"
