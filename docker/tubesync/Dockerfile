# syntax=docker/dockerfile:1.7
#
# TubeSync, as upstream ships it, plus one IceStore start script that gives
# every install its own DJANGO_SECRET_KEY (upstream falls back to one fixed
# key). The key is made on first start and kept in /config. Then upstream's
# s6-overlay /init takes over as PID 1 with the key in its environment.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/meeb/tubesync:v0.19.3

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="tubesync" \
      org.opencontainers.image.description="TubeSync with a per-install Django secret key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
