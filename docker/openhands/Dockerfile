# syntax=docker/dockerfile:1.7
#
# OpenHands Agent Canvas, as upstream ships it (ghcr.io/openhands/agent-canvas), plus one IceStore start script
# that makes the state and projects folders writable for the app user (uid
# 10001) on every start, then runs upstream as that user.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/openhands/agent-canvas:1.60.1

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="openhands" \
      org.opencontainers.image.description="OpenHands Agent Canvas with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["tini", "--", "/opt/agent-canvas/entrypoint.sh"]
