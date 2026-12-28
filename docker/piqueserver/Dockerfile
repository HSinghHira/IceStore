# syntax=docker/dockerfile:1.7
#
# piqueserver, as upstream ships it (ghcr.io/piqueserver/piqueserver), plus one IceStore start script
# that copies the default config, maps and scripts into /data on first start,
# runs the game on port 8413, gives the server its own admin password and
# prints it in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/piqueserver/piqueserver:v1.4.2

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="piqueserver" \
      org.opencontainers.image.description="piqueserver with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/app/venv/bin/piqueserver", "-d", "/data/config"]
