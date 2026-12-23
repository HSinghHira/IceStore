#!/bin/sh
# IceStore start script for Komf. Komf stops with "NoSuchFileException:
# /config/application.yml" when that file is missing, so the first start
# writes a starter one. Komf's web page saves your settings into it, and the
# KOMF_KOMGA_* / KOMF_KAVITA_* variables still override it.
set -eu

CONF=${KOMF_CONFIG_DIR:-/config}
mkdir -p "$CONF"
if [ ! -s "$CONF/application.yml" ]; then
  echo "[icestore] first start: writing $CONF/application.yml"
  cat > "$CONF/application.yml" <<'YMLEOF'
# Written by IceStore on the first start. Set things up on Komf's web page
# (it saves here) or edit this file. See
# https://github.com/Snd-R/komf#example-applicationyml-config
komga:
  eventListener:
    enabled: false
kavita:
  eventListener:
    enabled: false
YMLEOF
fi

cd /app
exec "$@"
