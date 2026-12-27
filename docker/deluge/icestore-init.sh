#!/bin/sh
# IceStore start step for Deluge (runs as root from /custom-cont-init.d,
# before Deluge starts):
#
#   - first start (no /config/web.conf yet): makes a web password, keeps it
#     in /config/.icestore-password and writes its salted hash to web.conf,
#     so the web UI never opens with upstream's default password "deluge".
#     Change it later in Preferences, Interface; this script leaves an
#     existing web.conf alone.
#   - first start (no core.conf yet): peers on port 7628, downloads in
#     /DATA/Downloads.
#   - prints the login in a CREDENTIALS box once the web UI answers.
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

PASS_FILE=/config/.icestore-password
if [ ! -f /config/web.conf ]; then
  umask 077
  head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE"
  pass=$(cat "$PASS_FILE")
  salt=$(head -c 20 /dev/urandom | od -An -tx1 | tr -d ' \n')
  sha=$(printf '%s%s' "$salt" "$pass" | sha1sum | cut -d' ' -f1)
  printf '{\n    "file": 2,\n    "format": 1\n}{\n    "first_login": false,\n    "pwd_salt": "%s",\n    "pwd_sha1": "%s"\n}\n' "$salt" "$sha" > /config/web.conf
  chown "${PUID:-911}:${PGID:-911}" /config/web.conf "$PASS_FILE" 2>/dev/null || chown abc:abc /config/web.conf "$PASS_FILE"
  log "first start: made the web password in $PASS_FILE."
fi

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

cred_reset
cred_add URL "http://<your ZimaOS IP>:7627"
if [ -s "$PASS_FILE" ]; then
  cred_add PASSWORD "$(cat "$PASS_FILE")"
  cred_note "The password made on first start. If you changed it in Preferences, Interface, use yours."
else
  cred_note "Use the web password you set in Preferences, Interface."
fi
cred_note "Change the password in Preferences, Interface."
nohup /usr/local/lib/icestore/credentials.sh http://127.0.0.1:8112/ >/proc/1/fd/1 2>&1 &
