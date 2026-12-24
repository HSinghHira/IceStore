#!/bin/sh
# IceStore start script for S3 Orchestrator (runs as root).
#
#   /data/config.yaml   S3 Orchestrator's config. Made on the first start,
#                       then never touched again: edit it to add buckets and
#                       cloud backends (it reloads on save, or restart).
#   /data/secrets.env   the keys written into that first config
#   /data/metadata.db   the SQLite metadata store
#   /data/local/store   the local backend's objects (served by rclone)
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

DATA=${ICESTORE_DATA:-/data}
SECRETS=$DATA/secrets.env
CONFIG=$DATA/config.yaml
mkdir -p "$DATA/local/store"
umask 077
touch "$SECRETS"
# Access key ids: 20 upper-case letters and digits, like AWS's.
keyid() {
  if ! grep -q "^$1=" "$SECRETS"; then
    echo "$1=$2$(openssl rand -hex 16 | tr 'a-f' 'A-F' | cut -c1-$((20 - ${#2})))" >> "$SECRETS"
  fi
}
keyid ROOT_ACCESS_KEY_ID AKIA
ensure_secret ROOT_SECRET_ACCESS_KEY 20
keyid FILES_ACCESS_KEY_ID FILE
ensure_secret FILES_SECRET_ACCESS_KEY 20
ensure_secret LOCAL_SECRET 20
ensure_secret UI_SESSION_SECRET 32
umask 022
for n in ROOT_SECRET_ACCESS_KEY FILES_SECRET_ACCESS_KEY LOCAL_SECRET UI_SESSION_SECRET; do
  [ -n "$(secret $n)" ] || { log "could not make $n (is openssl installed?)"; exit 1; }
done

if [ ! -s "$CONFIG" ]; then
  log "first start: writing $CONFIG"
  cat > "$CONFIG" <<CFG
# S3 Orchestrator config, made by IceStore on the first start. IceStore never
# changes it again. Full reference:
# https://github.com/afreidah/s3-orchestrator/blob/main/docs/configuration.md

server:
  listen_addr: "0.0.0.0:9000"

database:
  driver: sqlite
  path: "/data/metadata.db"

# Each bucket clients see, with the keys they sign requests with.
buckets:
  - name: "files"
    credentials:
      - access_key_id: "$(secret FILES_ACCESS_KEY_ID)"
        secret_access_key: "$(secret FILES_SECRET_ACCESS_KEY)"

# Where objects are really stored. "local" is a folder in this app's data
# folder (local/store), served by the rclone inside this container. Add your
# cloud providers below it, for example:
#
#  - name: "r2"
#    endpoint: "https://<account-id>.r2.cloudflarestorage.com"
#    region: "auto"
#    bucket: "my-bucket"
#    access_key_id: "..."
#    secret_access_key: "..."
#    quota_bytes: 10737418240   # 10 GB
#
# Then raise replication.factor to 2 to keep a copy on each.
backends:
  - name: "local"
    endpoint: "http://127.0.0.1:9100"
    region: "us-east-1"
    bucket: "store"
    access_key_id: "local"
    secret_access_key: "$(secret LOCAL_SECRET)"
    force_path_style: true
    unsigned_payload: true

routing_strategy: "pack"

replication:
  factor: 1

auth:
  root:
    access_key_id: "$(secret ROOT_ACCESS_KEY_ID)"
    secret_access_key: "$(secret ROOT_SECRET_ACCESS_KEY)"

ui:
  enabled: true
  path: "/ui"
  session_secret: "$(secret UI_SESSION_SECRET)"
CFG
fi
chown -R 10001:10001 "$DATA"
chmod 600 "$SECRETS" "$CONFIG"

cred_reset
cred_add "DASHBOARD" "http://<your ZimaOS IP>:7614/ui/"
cred_add "ROOT ACCESS KEY" "$(secret ROOT_ACCESS_KEY_ID)"
cred_add "ROOT SECRET KEY" "$(secret ROOT_SECRET_ACCESS_KEY)"
cred_add "S3 ENDPOINT" "http://<your ZimaOS IP>:7614"
cred_add "BUCKET" "files"
cred_add "BUCKET ACCESS KEY" "$(secret FILES_ACCESS_KEY_ID)"
cred_add "BUCKET SECRET KEY" "$(secret FILES_SECRET_ACCESS_KEY)"
cred_note "These are the keys from the first start. If you change config.yaml, the keys there win."
[ -z "${ICESTORE_DRY_RUN:-}" ] || { log "dry run: done"; exit 0; }
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:9000/health/ready &

log "starting the local backend (rclone serve s3 on 127.0.0.1:9100)"
su-exec 10001:10001 rclone serve s3 --addr 127.0.0.1:9100 \
  --auth-key "local,$(secret LOCAL_SECRET)" --force-path-style=true \
  --log-level NOTICE "$DATA/local" &
RCLONE=$!
i=0
while [ $i -lt 30 ] && ! curl -s -o /dev/null http://127.0.0.1:9100/; do sleep 1; i=$((i + 1)); done

su-exec 10001:10001 "$@" &
APP=$!
trap 'kill -TERM "$APP" "$RCLONE" 2>/dev/null' TERM INT
rc=0; wait "$APP" || rc=$?
wait "$APP" 2>/dev/null || true
kill -TERM "$RCLONE" 2>/dev/null || true
wait "$RCLONE" 2>/dev/null || true
exit "$rc"
