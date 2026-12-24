#!/bin/sh
# Starts one LibreChat service for supervisord (see supervisord.conf).
set -eu
# Every setting comes from the environment icestore-init exported.
case $1 in
  mongo)
    # The mongo image runs with chroot; /data/db inside it is /data/mongo.
    exec chroot /opt/rootfs/mongo /usr/bin/env -i \
      PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin HOME=/data/db TZ="${TZ:-UTC}" \
      /usr/local/bin/gosu mongodb mongod --bind_ip 127.0.0.1 --port 27017 --dbpath /data/db --noauth \
      --wiredTigerCacheSizeGB "${MONGO_CACHE_GB:-0.5}"
    ;;
  meili)
    exec su-exec node /usr/local/bin/meilisearch --db-path /data/meili/data.ms \
      --dump-dir /data/meili/dumps --http-addr 127.0.0.1:7700 --env production \
      --master-key "$MEILI_MASTER_KEY" --no-analytics
    ;;
  librechat)
    i=0
    until nc -z 127.0.0.1 27017 2>/dev/null; do
      i=$((i+1)); [ "$i" -gt 300 ] && { echo "MongoDB did not start"; exit 1; }
      sleep 1
    done
    cd /app
    exec su-exec node env NODE_ENV=production node api/server/index.js
    ;;
esac
echo "unknown service $1"; exit 1
