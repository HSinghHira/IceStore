# syntax=docker/dockerfile:1.7
#
# Storyteller, as upstream ships it (registry.gitlab.com/storyteller-platform/storyteller), plus one IceStore start script
# that gives every install its own secret key (made on first start, kept in
# /data).
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM registry.gitlab.com/storyteller-platform/storyteller:web-v2.14.28

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="storyteller" \
      org.opencontainers.image.description="Storyteller with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["entrypoint.sh", "node", "--enable-source-maps", "server.js"]
