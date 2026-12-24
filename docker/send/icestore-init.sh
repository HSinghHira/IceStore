#!/bin/sh
# IceStore start script for Send: make the data folders, give them to the
# right users, drop blank settings (ZimaOS passes them as empty strings, and
# Send would read an empty number or list as invalid), start supervisord.
set -eu
mkdir -p /data/uploads /data/redis
chown -R app:app /data/uploads
chown -R redis:redis /data/redis

# Settings that must keep the image's value when left blank.
[ -n "${FILE_DIR:-}" ] || export FILE_DIR=/data/uploads
[ -n "${REDIS_HOST:-}" ] || export REDIS_HOST=127.0.0.1
[ -n "${REDIS_PORT:-}" ] || export REDIS_PORT=6379
[ -n "${DETECT_BASE_URL:-}" ] || export DETECT_BASE_URL=true
export PORT=1443
for name in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do
  unset "$name"
done

echo "[icestore] starting Redis and Send on port 1443"
exec supervisord -c /etc/supervisor/icestore.conf
