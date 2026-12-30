# syntax=docker/dockerfile:1.7
#
# Lab Dash, as upstream ships it, plus one IceStore start script that
# makes this install's own secrets on first start (docker/lab-dash/icestore-init.sh).
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/anthonygress/lab-dash:v2.1.2

USER 0:0
# --chmod, not a RUN chmod: the upstream image may run as a non-root user.
COPY --chmod=755 icestore-init.sh /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="lab-dash" \
      org.opencontainers.image.description="Lab Dash with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "index.js"]
