#!/usr/bin/with-contenv bash
# shellcheck shell=bash
# /data is the whole ZimaOS /DATA folder and the snapshots live inside it, in
# /DATA/AppData/rsnapshot/snapshots. Leave that folder out of every backup,
# once, so rsnapshot never copies its own snapshots.
CONF=/config/rsnapshot.conf
if [ -f "$CONF" ] && ! grep -q 'icestore: skip snapshots' "$CONF"; then
  printf '\n# icestore: skip snapshots (they are inside /data)\nexclude\t/AppData/rsnapshot/snapshots/\n' >> "$CONF"
  echo "[icestore] rsnapshot.conf: left /data/AppData/rsnapshot/snapshots out of backups"
fi
