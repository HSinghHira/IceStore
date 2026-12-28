# syntax=docker/dockerfile:1.7
#
# NullClaw, as upstream ships it (ghcr.io/nullclaw/nullclaw), plus one IceStore start script
# that gives every install its own gateway token (for the web channel at /ws),
# made on the first start and kept in the data folder, lets the gateway
# listen on your network, and waits for an AI provider to be set.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/nullclaw/nullclaw:v2026.5.29

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="nullclaw" \
      org.opencontainers.image.description="NullClaw with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["nullclaw", "gateway", "--port", "3000", "--host", "0.0.0.0"]
