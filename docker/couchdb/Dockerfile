# syntax=docker/dockerfile:1.7
#
# Apache CouchDB, as upstream ships it, plus one IceStore start script that gives
# every install its own login (made on first start, kept in the data folder)
# and prints it in a CREDENTIALS box. Then upstream's own start runs.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM couchdb:3.5.4

# One server, not a cluster: make the system databases on first start.
COPY icestore.ini /opt/couchdb/etc/default.d/50-icestore.ini

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="couchdb" \
      org.opencontainers.image.description="Apache CouchDB with a per-install login" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["tini", "--", "/usr/local/bin/icestore-init"]
CMD ["/opt/couchdb/bin/couchdb"]
