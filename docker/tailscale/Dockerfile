# syntax=docker/dockerfile:1.7
#
# Tailscale, as upstream ships it (containerboot runs tailscaled and logs in),
# plus one IceStore start script that also serves Tailscale's own web UI
# (`tailscale web`) on port 7264, so the app has a page to open in ZimaOS:
# it shows the device's status and has the Log in button.
#
# The image is upstream's ghcr.io copy of tailscale/tailscale (same build,
# no Docker Hub pull limits). The daily bumper (update-upstream.yml) moves
# the tag below.

FROM ghcr.io/tailscale/tailscale:v1.106.6

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

# Kernel networking (a real tailscale0 interface on the host), so ZimaOS and
# every app on it can reach the tailnet and subnet routes / exit node work.
# State in the data folder, log in only once, keep ZimaOS's own DNS.
ENV TS_STATE_DIR=/var/lib/tailscale \
    TS_USERSPACE=false \
    TS_AUTH_ONCE=true \
    TS_SOCKET=/tmp/tailscaled.sock \
    TAILSCALE_WEB_PORT=7264

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD wget -q -O /dev/null "http://127.0.0.1:${TAILSCALE_WEB_PORT:-7264}/" || exit 1

LABEL org.opencontainers.image.title="tailscale" \
      org.opencontainers.image.description="Tailscale with its web UI on port 7264" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/containerboot"]
