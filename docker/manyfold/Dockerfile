# syntax=docker/dockerfile:1.7
#
# Manyfold (the all-in-one "solo" image with its own database and Redis),
# plus one IceStore start script that makes SECRET_KEY_BASE once per install
# and keeps it in /config. Upstream needs it set and has no default.
# Then upstream's s6-overlay /init takes over with the key in its environment.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/manyfold3d/manyfold-solo:0.154.4

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="manyfold" \
      org.opencontainers.image.description="Manyfold solo with a per-install SECRET_KEY_BASE" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
