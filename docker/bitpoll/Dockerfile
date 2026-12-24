# syntax=docker/dockerfile:1.7
#
# Bitpoll, as upstream ships it, plus one IceStore start script: a settings
# file with per-install keys and a SQLite database in /opt/storage, made on
# the first start.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/fsinfuhh/bitpoll:0.11.0

USER root
COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="bitpoll" \
      org.opencontainers.image.description="Bitpoll with per-install keys and SQLite on first start" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
