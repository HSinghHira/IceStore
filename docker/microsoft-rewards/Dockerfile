# syntax=docker/dockerfile:1.7
#
# Microsoft-Rewards-Script, as upstream ships it, plus one IceStore start
# script. The script turns on upstream's Control API (so the app has a port
# ZimaOS can show) with an API token made once per install, kept in the
# config folder and shown in the CREDENTIALS banner. Upstream refuses to
# listen on the network without a token.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/thenetsky/microsoft-rewards-script:5.0.0

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY icestore-healthcheck.sh /usr/local/bin/icestore-healthcheck
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/icestore-healthcheck \
             /usr/local/lib/icestore/credentials.sh

# Set in the image so `docker exec` (the healthcheck) sees it too.
ENV API_MODE=true \
    API_PORT=3010

# Upstream's healthcheck needs the token, which only the start script knows.
HEALTHCHECK --interval=60s --timeout=5s --start-period=60s --retries=3 \
    CMD ["/usr/local/bin/icestore-healthcheck"]

LABEL org.opencontainers.image.title="microsoft-rewards" \
      org.opencontainers.image.description="Microsoft-Rewards-Script with the Control API on and a per-install API token" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/icestore-init"]
