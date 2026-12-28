#!/bin/bash
# IceStore start script for diskover (the image's entrypoint; runs as root,
# then hands over to linuxserver's /init). diskover needs Elasticsearch;
# this image runs Elasticsearch 7.17 inside the container (s6 service
# svc-elasticsearch on 127.0.0.1:9200, data in /config/elasticsearch), so it
# is one app with one folder.
#
#   - ES_HOST and ES_PORT point diskover at it.
#   - diskover's first login is diskover / darkdata, and it asks for a new
#     password on that first login.
set -euo pipefail
LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

for v in $(env | sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=$/\1/p'); do
  unset "$v" 2>/dev/null || true
done
export ES_HOST=127.0.0.1 ES_PORT=9200

cred_reset
cred_add URL "http://<your ZimaOS IP>:8543"
cred_add USERNAME diskover
cred_add PASSWORD darkdata
cred_note "That password only works once: diskover asks you to pick a new one on the first login."
cred_note "Make an index first: see the app's tips, or edit the crontab in /DATA/AppData/diskover/config."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:80/login.php &

exec /init "$@"
