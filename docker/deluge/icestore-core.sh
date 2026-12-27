#!/bin/sh
# IceStore first-start step for Deluge, run by linuxserver's init from
# /custom-cont-init.d after it has put its default core.conf in place.
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

# First start: listen for peers on the published torrent port (7628, TCP and
# UDP) instead of a random one, so incoming connections reach Deluge, and
# download to /DATA/Downloads. Upstream's init has already put its default
# core.conf in place; this edits it once (marker file), then leaves it alone.
MARK=/config/.icestore-core-set
if [ -f /config/core.conf ] && [ ! -f "$MARK" ]; then
  /lsiopy/bin/python3 - /config/core.conf <<'PY'
import json, sys
p = sys.argv[1]
text = open(p).read()
dec = json.JSONDecoder()
head, i = dec.raw_decode(text)
body, _ = dec.raw_decode(text[i:].lstrip())
body["listen_ports"] = [7628, 7628]
body["random_port"] = False
body["download_location"] = "/DATA/Downloads"
open(p, "w").write(json.dumps(head, indent=4) + json.dumps(body, indent=4, sort_keys=True))
PY
  touch "$MARK"
  chown "${PUID:-911}:${PGID:-911}" /config/core.conf "$MARK" 2>/dev/null || true
  log "first start: peers on port 7628, downloads in /DATA/Downloads."
fi

