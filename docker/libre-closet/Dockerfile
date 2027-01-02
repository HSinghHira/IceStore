# syntax=docker/dockerfile:1.7
#
# Libre Closet, as upstream ships it, plus one IceStore start script that
# makes this install's own secrets on first start (docker/libre-closet/icestore-init.sh).
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/lazztech/libre-closet:0.7.0

# --chmod, not a RUN chmod: the upstream image may run as a non-root user.
COPY --chmod=755 icestore-init.sh /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="libre-closet" \
      org.opencontainers.image.description="Libre Closet with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["npm", "run", "start:prod"]
