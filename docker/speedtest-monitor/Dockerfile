# syntax=docker/dockerfile:1.7
#
# Speedtest Monitor, as upstream ships it, plus one IceStore start script that
# makes this install's own secrets on first start (docker/speedtest-monitor/icestore-init.sh).
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/greite/speedtest-monitor:1.24.33

USER 0:0
# --chmod, not a RUN chmod: the upstream image may run as a non-root user.
COPY --chmod=755 icestore-init.sh /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="speedtest-monitor" \
      org.opencontainers.image.description="Speedtest Monitor with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["bun", "server.ts"]
