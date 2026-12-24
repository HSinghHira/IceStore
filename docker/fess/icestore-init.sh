#!/bin/bash
# IceStore start script for Fess (runs as root).
#
#   /data/opensearch   the search index (OpenSearch data folder)
#   /data/dictionary   the dictionaries you edit in the Fess admin console
#   /data/secrets.env  the first admin password and the cipher key, made on
#                      the first start
#
# OpenSearch runs as "opensearch" on 127.0.0.1:9200 only (single node, no
# security plugin, so nothing outside the container can reach it). Fess is
# started by upstream's run.sh as "fess". When Fess stops, so does OpenSearch.
set -eu

LOG_TAG=icestore
. /usr/local/lib/icestore/lib.sh

DATA=/data
SECRETS=$DATA/secrets.env
mkdir -p "$DATA/opensearch" "$DATA/dictionary"
chown opensearch:opensearch "$DATA/opensearch" "$DATA/dictionary"
umask 077
touch "$SECRETS"
ensure_secret FESS_INITIAL_PASSWORD 8
ensure_secret FESS_CIPHER_KEY 16
umask 022

# Empty variables from the app settings mean "use the default".
for v in $(env | sed -n 's/^\([A-Z][A-Z0-9_]*\)=$/\1/p'); do unset "$v"; done

OS_HEAP=${OPENSEARCH_HEAP:-1g}
log "starting OpenSearch (heap $OS_HEAP)"
cd /usr/share/opensearch
setpriv --reuid=opensearch --regid=opensearch --init-groups \
  env -i PATH=/usr/share/opensearch/jdk/bin:/usr/share/opensearch/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    HOME=/usr/share/opensearch \
    JAVA_HOME=/usr/share/opensearch/jdk \
    OPENSEARCH_JAVA_HOME=/usr/share/opensearch/jdk \
    LD_LIBRARY_PATH=/usr/share/opensearch/plugins/opensearch-knn/lib:/usr/share/opensearch/plugins/opensearch-neural-search/lib \
    OPENSEARCH_JAVA_OPTS="-Xms$OS_HEAP -Xmx$OS_HEAP" \
    DISABLE_INSTALL_DEMO_CONFIG=true \
    DISABLE_SECURITY_PLUGIN=true \
    FESS_DICTIONARY_PATH="$DATA/dictionary" \
    TZ="${TZ:-UTC}" \
    node.name=fess-search \
    cluster.name=fess-search \
    discovery.type=single-node \
    network.host=127.0.0.1 \
    http.port=9200 \
    path.data="$DATA/opensearch" \
    node.roles=cluster_manager,data,ingest,ml \
    ./opensearch-docker-entrypoint.sh opensearch &
OS_PID=$!

stop_all() {
  trap '' TERM INT
  [ -n "${FESS_PID:-}" ] && kill -TERM "$FESS_PID" 2>/dev/null && wait "$FESS_PID" 2>/dev/null
  kill -TERM "$OS_PID" 2>/dev/null
  wait "$OS_PID" 2>/dev/null
  exit 0
}
trap stop_all TERM INT

for i in $(seq 1 180); do
  if curl -fs -o /dev/null --max-time 5 http://127.0.0.1:9200/_cluster/health; then break; fi
  [ -d "/proc/$OS_PID" ] || { log "OpenSearch stopped while starting"; exit 1; }
  sleep 2
done
log "OpenSearch is up"

export SEARCH_ENGINE_HTTP_URL=http://127.0.0.1:9200
export FESS_DICTIONARY_PATH="$DATA/dictionary/"
export FESS_CONFIG_INDEX_USER_INITIAL_PASSWORD="$(secret FESS_INITIAL_PASSWORD)"
export FESS_CONFIG_APP_CIPHER_KEY="$(secret FESS_CIPHER_KEY)"
[ -z "${FESS_HEAP:-}" ] || export FESS_HEAP_SIZE="$FESS_HEAP"
unset LD_LIBRARY_PATH OPENSEARCH_HEAP FESS_HEAP

url=${PUBLIC_URL:-http://localhost:7465}
cred_reset
cred_add URL "$(cred_url "${url%/}/admin/")"
cred_add Username admin
cred_add Password "$(secret FESS_INITIAL_PASSWORD)"
cred_note "This is the first password. Fess asks you to set a new one when you sign in. If you change it, this banner still shows the first one."
/usr/local/lib/icestore/credentials.sh http://127.0.0.1:8080/api/v2/health &

cd /usr/share/fess
./run.sh &
FESS_PID=$!
rc=0; wait "$FESS_PID" || rc=$?
wait "$FESS_PID" 2>/dev/null || true
kill -TERM "$OS_PID" 2>/dev/null
wait "$OS_PID" 2>/dev/null || true
exit "$rc"
