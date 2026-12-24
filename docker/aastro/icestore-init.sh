#!/bin/sh
# IceStore start script for Aastro: write a starter config on first start,
# check it, then run the gateway. The config in /data is never overwritten.
set -eu
CONF="${AASTRO_CONFIG:-/data/aastro.yaml}"
[ -n "$CONF" ] || CONF=/data/aastro.yaml
mkdir -p "$(dirname "$CONF")"

if [ ! -s "$CONF" ]; then
  echo "[icestore] writing a starter config to $CONF"
  cat > "$CONF.tmp" <<'YAML'
# Aastro configuration, made by IceStore on first start.
# Every option is explained in
# https://github.com/voidrunner3074/aastro/blob/main/sample.config.yaml
# Edit this file, then restart the app.
schema: v1

gateway:
  server:
    port: 7805            # gateway port (published by IceStore)
  admin:
    port: 9090            # /__health, /__ready and /metrics
    bind_addr: 0.0.0.0
    enable_pprof: false

  routing:
    flows:
      # Example route: GET /api/example asks the gateway's own health
      # endpoint. Replace it with your own routes and upstreams.
      - path: /api/example
        method: GET
        upstreams:
          - name: self
            hosts: http://127.0.0.1:9090
            path: /__health
            timeout: 2s
YAML
  mv "$CONF.tmp" "$CONF"
fi
chown -R aastro:aastro "$(dirname "$CONF")" 2>/dev/null || true

if ! aastro -t -c "$CONF"; then
  echo "[icestore] $CONF has errors (see above); fix it in the Files app and restart"
fi

echo "[icestore] starting Aastro on port 7805 with $CONF"
exec aastro -c "$CONF" "$@"
