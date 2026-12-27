# syntax=docker/dockerfile:1.7
#
# ArangoDB, as upstream ships it (arangodb), plus one IceStore start script
# that gives every install its own root password (made on first start, kept in
# /var/lib/arangodb3) and prints it in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM arangodb:3.12.15

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="arangodb" \
      org.opencontainers.image.description="ArangoDB with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/entrypoint.sh", "arangod"]
