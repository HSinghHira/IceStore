#!/bin/sh
# IceStore start script for OpenCanary.
#
#   - /data/opencanary.conf is the person's own config. It is written once, on
#     first start, from upstream's sample with the FTP, HTTP (fake NAS login),
#     SSH and Telnet decoys on and events logged to /data/opencanary.log. After
#     that it is never changed; edit it in the Files app and restart the app.
#   - On every start that file is copied to /etc/opencanaryd/opencanary.conf
#     with the app's variables added on top (OPENCANARY_NODE_ID,
#     OPENCANARY_WEBHOOK_URL, OPENCANARY_SLACK_WEBHOOK_URL,
#     OPENCANARY_TEAMS_WEBHOOK_URL, OPENCANARY_IGNORE_IPS). Blank means "leave
#     the file's value".
#   - Then upstream's opencanaryd runs with the image's arguments.
set -eu

DATA=${OPENCANARY_DATA:-/data}
CONF=$DATA/opencanary.conf
LOG=$DATA/opencanary.log
PIDFILE=/var/run/opencanaryd.pid
log() { echo "[icestore] $*"; }

mkdir -p "$DATA" /etc/opencanaryd || { log "cannot create $DATA"; exit 1; }
touch "$DATA/.icestore-write-test" 2>/dev/null || { log "cannot write to $DATA; check the app's data folder"; exit 1; }
rm -f "$DATA/.icestore-write-test"

python3 /usr/local/lib/icestore/icestore-config.py "$CONF" "$LOG" /etc/opencanaryd/opencanary.conf || exit 1

# The log file is opened before opencanaryd drops to nobody, but keep it
# writable for nobody too, so a rotated or recreated file still works.
touch "$LOG"
chown nobody:nogroup "$LOG" 2>/dev/null || true

# A pid file left by the last run would make twistd think it is already
# running (after a restart its own pid is often the same number).
rm -f "$PIDFILE"

if [ "${1:-}" != "" ] && [ "${1#-}" = "$1" ]; then
  exec "$@"
fi
exec opencanaryd "$@"
