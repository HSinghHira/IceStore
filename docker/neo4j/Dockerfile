# syntax=docker/dockerfile:1.7
#
# Neo4j, as upstream ships it (neo4j), plus one IceStore start script
# that gives every install its own neo4j password (made on first start, kept in
# /data) and prints it in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM neo4j:2026.11.0

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="neo4j" \
      org.opencontainers.image.description="Neo4j with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["tini", "-g", "--", "/startup/docker-entrypoint.sh", "neo4j"]
