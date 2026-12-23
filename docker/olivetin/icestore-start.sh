#!/bin/bash
# IceStore start script for OliveTin. Runs as root:
#   - first start: copies upstream's example config into /config;
#   - hands /config to OliveTin's user (olivetin), so it can save there.
# Then OliveTin runs as that user, as upstream runs it.
set -euo pipefail

if [ ! -s /config/config.yaml ]; then
  echo "[icestore] no config.yaml in /config: copying OliveTin's example config"
  cp -an /opt/olivetin-config.dist/. /config/
fi
chown -R olivetin:olivetin /config

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  echo "[icestore] dry run: config ready, stopping"
  exit 0
fi

exec setpriv --reuid=olivetin --regid=olivetin --init-groups "$@"
