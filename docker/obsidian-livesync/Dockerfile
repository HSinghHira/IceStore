# syntax=docker/dockerfile:1.7
#
# Apache CouchDB, as upstream ships it, set up for Self-hosted LiveSync
# (the Obsidian sync plugin), plus one IceStore start script: on the first
# start it writes the CouchDB settings LiveSync needs (single node, sign-in
# required, CORS for the Obsidian apps, large requests) and makes this
# install's admin password.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM couchdb:3.5.4

RUN apt-get update \
 && apt-get install -y --no-install-recommends openssl \
 && rm -rf /var/lib/apt/lists/*
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="obsidian-livesync" \
      org.opencontainers.image.description="CouchDB ready for Self-hosted LiveSync, with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["tini", "--", "/usr/local/bin/icestore-init"]
CMD ["/opt/couchdb/bin/couchdb"]
