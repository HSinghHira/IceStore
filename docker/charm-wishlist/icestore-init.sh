#!/bin/sh
# IceStore start script for Wishlist. Wishlist keeps everything in
# ./.wishlist (config.yaml, server_ed25519 host key, client_ed25519 key,
# known_hosts), so it runs from /data. On the first start a config.yaml is
# written with one entry: this ZimaOS box over SSH (172.17.0.1 is the host
# as seen from Docker's default network). Edit /data/.wishlist/config.yaml
# afterwards; it is never overwritten.
set -eu

log() { echo "[icestore] $*"; }
mkdir -p /data/.wishlist
cd /data
if [ ! -f .wishlist/config.yaml ] && [ ! -f .wishlist/config.yml ] && [ ! -f .wishlist/config ]; then
  cat > .wishlist/config.yaml <<'YAML'
# Wishlist config (https://github.com/charmbracelet/wishlist).
# Add one entry under endpoints for every computer you want in the list,
# then restart the app.
listen: 0.0.0.0
port: 2222
endpoints:
  - name: zimaos
    address: 172.17.0.1:22
    description: "This ZimaOS box"
YAML
  log "first start: wrote /data/.wishlist/config.yaml with one entry (this box). Edit it to add your servers."
fi
[ -z "${AIO_DRY_RUN:-}" ] || exit 0
exec /usr/local/bin/wishlist "$@"
