#!/bin/sh
# IceStore start script for Apache Solr. Runs as root: makes /var/solr
# belong to the solr user (8983), then runs upstream's docker-entrypoint.sh
# as that user, so the data folder ZimaOS creates (owned by root) works.
set -eu

mkdir -p /var/solr
chown -R "${SOLR_UID:-8983}:${SOLR_GID:-8983}" /var/solr

exec setpriv --reuid="${SOLR_UID:-8983}" --regid="${SOLR_GID:-8983}" --init-groups \
  docker-entrypoint.sh "$@"
