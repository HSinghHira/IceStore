#!/bin/sh
# IceStore start script for Prometheus (the image's entrypoint; runs as root):
#
#   - /prometheus/prometheus.yml: copied from upstream's example on first
#     start, never overwritten; edit it and restart (or POST /-/reload)
#   - metrics are stored in /prometheus/data
#   - extra flags from the compose command are passed on
set -eu

DATA=/prometheus
mkdir -p "$DATA/data"
if [ ! -f "$DATA/prometheus.yml" ]; then
  cp /etc/prometheus/prometheus.yml "$DATA/prometheus.yml"
  echo "[icestore] copied the example prometheus.yml to $DATA"
fi

exec /bin/prometheus \
  --config.file="$DATA/prometheus.yml" \
  --storage.tsdb.path="$DATA/data" \
  --storage.tsdb.retention.time="${RETENTION:-15d}" \
  --web.enable-lifecycle \
  "$@"
