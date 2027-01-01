# syntax=docker/dockerfile:1.7
#
# OpenClaw, as upstream ships it, plus one IceStore start script that:
#   - gives every install its own Gateway token (made on first start, kept
#     in /home/node/.openclaw/icestore-secrets.env) and prints it in a
#     CREDENTIALS box;
#   - sets gateway.mode=local and gateway.bind=lan on first start, which
#     upstream's onboarding would otherwise ask for;
#   - makes the bind folder ZimaOS creates as root writable for node.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/openclaw/openclaw:2026.12.26

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="openclaw" \
      org.opencontainers.image.description="OpenClaw Gateway with a per-install token and LAN access set up" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV HOME=/home/node \
    OPENCLAW_HOME=/home/node \
    OPENCLAW_STATE_DIR=/home/node/.openclaw \
    OPENCLAW_CONFIG_PATH=/home/node/.openclaw/openclaw.json \
    OPENCLAW_CONFIG_DIR=/home/node/.openclaw \
    OPENCLAW_WORKSPACE_DIR=/home/node/.openclaw/workspace \
    OPENCLAW_GATEWAY_PORT=18789

EXPOSE 18789
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD ["node", "/app/dist/docker-healthcheck.js"]

ENTRYPOINT ["tini", "-s", "--", "/usr/local/bin/icestore-init"]
CMD []
