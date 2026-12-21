# syntax=docker/dockerfile:1.7
#
# Transmute, as upstream ships it, plus one IceStore start script that gives
# every install its own AUTH_SECRET_KEY (made on first start, kept in the data
# folder). Upstream makes a new random key on every start when none is set,
# which signs everyone out after each restart or update.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/transmute-app/transmute:2.5.0

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="transmute" \
      org.opencontainers.image.description="Transmute with a per-install sign-in key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
