# syntax=docker/dockerfile:1.7
#
# AnyCable, as upstream ships it (anycable/anycable-go), plus one IceStore start script
# that gives every install its own application secret (made on first start,
# kept in /data), runs standalone with no RPC by default and prints the
# secret in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM anycable/anycable-go:1.6.23-alpine

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="anycable" \
      org.opencontainers.image.description="AnyCable with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/anycable-go"]
