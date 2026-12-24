#!/bin/sh
# IceStore start script for SyncTube: the data folder (/app/user, where
# SyncTube keeps config.json, users.json, state.json, logs and the video
# cache) is made by ZimaOS as root, so give it to the app user, then start
# the server as that user on port 4200.
set -eu
mkdir -p /app/user
chown -R app:app /app/user
# The port is fixed inside the container; the compose file maps it.
export PORT=4200
echo "[icestore] starting SyncTube on port 4200 (open /setup on the first visit to make the admin)"
exec su-exec app:app node /app/build/server.js "$@"
