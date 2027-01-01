# syntax=docker/dockerfile:1.7
#
# keepIT, as upstream ships it, plus one IceStore start script that
# makes this install's own secrets on first start (docker/keepit/icestore-init.sh).
# The daily bumper (update-upstream.yml) moves the tag below.

FROM richy1989/keepit:1.12.2

# --chmod, not a RUN chmod: the upstream image may run as a non-root user.
COPY --chmod=755 icestore-init.sh /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="keepit" \
      org.opencontainers.image.description="keepIT with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
