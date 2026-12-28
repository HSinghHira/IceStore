# syntax=docker/dockerfile:1.7
#
# Arma 3 Server, as upstream ships it (ghcr.io/brettmayson/arma3server/arma3server), plus one IceStore start script
# that writes a starter server config with its own admin password on first
# start, waits until a Steam login is set, and prints the admin password
# in a CREDENTIALS box.
# Then upstream's own start runs, unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/brettmayson/arma3server/arma3server:v2

USER 0:0
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN ["/bin/sh", "-c", "chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh"]

LABEL org.opencontainers.image.title="arma3-server" \
      org.opencontainers.image.description="Arma 3 Server with per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["python3", "/launch.py"]
