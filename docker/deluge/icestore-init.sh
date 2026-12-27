#!/bin/sh
# IceStore start script for Deluge (the image's entrypoint; runs as root
# before linuxserver's /init):
#
#   - first start (no /config/web.conf yet): makes a web password, keeps it
#     in /config/.icestore-password and writes its salted hash to web.conf,
#     so the web UI never opens with upstream's default password "deluge".
#     Change it later in Preferences, Interface; this script leaves an
#     existing web.conf alone.
#   - icestore-core.sh (in /custom-cont-init.d) sets the torrent port and the
#     download folder once.
#   - prints the login in a CREDENTIALS box once the web UI answers.
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

PASS_FILE=/config/.icestore-password
mkdir -p /config
if [ ! -f /config/web.conf ]; then
  umask 077
  head -c 12 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$PASS_FILE"
  pass=$(cat "$PASS_FILE")
  salt=$(head -c 20 /dev/urandom | od -An -tx1 | tr -d ' \n')
  sha=$(printf '%s%s' "$salt" "$pass" | sha1sum | cut -d' ' -f1)
  printf '{\n    "file": 2,\n    "format": 1\n}{\n    "first_login": false,\n    "pwd_salt": "%s",\n    "pwd_sha1": "%s"\n}\n' "$salt" "$sha" > /config/web.conf
  chown "${PUID:-911}:${PGID:-911}" /config/web.conf "$PASS_FILE"
  log "first start: made the web password in $PASS_FILE."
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
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8112/ &

exec /init "$@"
