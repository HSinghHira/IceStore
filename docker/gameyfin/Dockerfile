# syntax=docker/dockerfile:1.7
#
# Gameyfin, as upstream ships it, plus one IceStore start script that makes
# APP_KEY (the AES key that encrypts saved settings) once per install and
# keeps it in /opt/gameyfin. Upstream needs it set by hand and has no default.
# Then upstream's own entrypoint runs, under tini as before.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/gameyfin/gameyfin:2.8.2

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="gameyfin" \
      org.opencontainers.image.description="Gameyfin with a per-install APP_KEY" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/icestore-init"]
