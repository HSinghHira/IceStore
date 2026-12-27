# syntax=docker/dockerfile:1.7
#
# Deluge, as linuxserver.io ships it, plus:
#   - one IceStore start script that gives every install its own web
#     password on first start instead of upstream's default "deluge", and
#     prints it in a CREDENTIALS box;
#   - a custom-cont-init.d step that sets the torrent port and download
#     folder once.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/deluge:2.2.0-ls391

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY icestore-core.sh /custom-cont-init.d/10-icestore-core
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /custom-cont-init.d/10-icestore-core /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="deluge" \
      org.opencontainers.image.description="Deluge with a per-install web password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
