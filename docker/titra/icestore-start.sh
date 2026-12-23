#!/bin/bash
# IceStore start script for Titra.
#
# Starts MongoDB (upstream's second container) on the loopback with its
# files in /data/mongodb (its log in /data/mongod.log), waits until it answers, then runs Titra in the
# foreground as the mongodb user. If either one stops, the container
# stops, so Docker's restart policy brings both back together.
set -eu

# Not /data/db: the mongo base image declares /data/db and /data/configdb
# as volumes of their own, which would hide the files from the /data bind.
mkdir -p /data/mongodb
: >> /data/mongod.log
chown -R mongodb:mongodb /data/mongodb /data/mongod.log

# Titra needs ROOT_URL; without one, use the address the store gives it.
export ROOT_URL=${ROOT_URL:-http://localhost:3000}

if [ "${AIO_DRY_RUN:-}" = "1" ]; then
  node --version >/dev/null
  test -f /app/bundle/main.js
  echo "[icestore] dry run: ROOT_URL=$ROOT_URL, node and Titra in place"
  exit 0
fi

setpriv --reuid=mongodb --regid=mongodb --init-groups \
  mongod --bind_ip 127.0.0.1 --port 27017 --dbpath /data/mongodb --quiet \
  --logpath /data/mongod.log --logappend &
mongo_pid=$!

i=0
until mongosh --quiet --eval 'db.runCommand({ping:1}).ok' 127.0.0.1:27017/admin >/dev/null 2>&1; do
  i=$((i + 1))
  if [ "$i" -gt 120 ] || ! kill -0 "$mongo_pid" 2>/dev/null; then
    echo "[icestore] MongoDB did not start" >&2
    exit 1
  fi
  sleep 1
done
echo "[icestore] MongoDB is ready"

chown mongodb "/proc/$$/fd/1" "/proc/$$/fd/2"
cd /app
setpriv --reuid=mongodb --regid=mongodb --init-groups "$@" &
app_pid=$!

trap 'kill "$app_pid" 2>/dev/null; kill "$mongo_pid" 2>/dev/null' TERM INT

while kill -0 "$app_pid" 2>/dev/null && kill -0 "$mongo_pid" 2>/dev/null; do
  sleep 2
done
kill "$app_pid" 2>/dev/null || true
kill "$mongo_pid" 2>/dev/null || true
wait "$mongo_pid" 2>/dev/null || true
exit 1
