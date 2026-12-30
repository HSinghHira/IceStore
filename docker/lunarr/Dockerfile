# syntax=docker/dockerfile:1.7
#
# Lunarr, as upstream ships it, plus one IceStore start script that
# makes this install's own secrets on first start (docker/lunarr/icestore-init.sh).
# The daily bumper (update-upstream.yml) moves the tag below.

FROM sayem314/lunarr:0.11.0

USER 0:0
# --chmod, not a RUN chmod: the upstream image may run as a non-root user.
COPY --chmod=755 icestore-init.sh /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="lunarr" \
      org.opencontainers.image.description="Lunarr with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "scripts/start.mjs"]
