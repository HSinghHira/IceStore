# syntax=docker/dockerfile:1.7
#
# Warpgate, as upstream ships it, plus one IceStore start script that runs
# Warpgate's unattended setup on the first start with a per-install admin
# password (shown in the CREDENTIALS box), so no `warpgate setup` by hand.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/warp-tech/warpgate:v0.32.0

# Upstream's image has no shell; a static busybox runs the start script. It
# runs as root so it can use the folder ZimaOS makes for /data.
USER 0:0
COPY --from=busybox:1.38.0-musl /bin/busybox /bin/busybox
RUN ["/bin/busybox", "--install", "-s", "/bin"]

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV WARPGATE_CONFIG=/data/warpgate.yaml

LABEL org.opencontainers.image.title="warpgate" \
      org.opencontainers.image.description="Warpgate set up on first start with a per-install admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/usr/local/bin/warpgate", "run"]
