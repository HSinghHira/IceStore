#!/bin/bash
# Starts one Fuiz service for supervisord.
# Usage: fuiz-svc <web|gameserver|corkboard|nginx>
set -euo pipefail
svc=${1:?usage: fuiz-svc <web|gameserver|corkboard|nginx>}

# The Rust servers are Debian (glibc) programs on an Alpine base: start them
# through the glibc loader copied from their image.
glibc_run() { exec /opt/glibc/ld-linux-x86-64.so.2 --library-path /opt/glibc "$@"; }

case $svc in
  web)
    cd /app
    export PORT=3000 HOST=127.0.0.1
    exec /usr/local/bin/docker-entrypoint.sh bun /app/build/index.js
    ;;
  gameserver)
    export FUIZ_HOSTNAME=127.0.0.1 FUIZ_PORT=8081
    glibc_run /opt/fuiz/fuiz-server
    ;;
  corkboard)
    export CORKBOARD_HOSTNAME=127.0.0.1 CORKBOARD_PORT=5040 CORKBOARD_STORAGE_DIR=/data/corkboard
    glibc_run /opt/fuiz/corkboard-server
    ;;
  nginx)
    exec nginx -c /etc/nginx/icestore.conf -g 'daemon off;'
    ;;
  *) echo "unknown service $svc"; exit 1 ;;
esac
