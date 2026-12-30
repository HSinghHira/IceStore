# syntax=docker/dockerfile:1.7
#
# Sonobarr, as upstream ships it, plus one IceStore start script that
# makes this install's own secrets on first start (docker/sonobarr/icestore-init.sh).
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/dodelidoo-labs/sonobarr:0.13.0

# --chmod, not a RUN chmod: the upstream image may run as a non-root user.
COPY --chmod=755 icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common --chmod=755 lib.sh credentials.sh /usr/local/lib/icestore/

LABEL org.opencontainers.image.title="sonobarr" \
      org.opencontainers.image.description="Sonobarr with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
