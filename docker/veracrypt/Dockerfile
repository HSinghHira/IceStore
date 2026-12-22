# syntax=docker/dockerfile:1.7
#
# VeraCrypt for ZimaOS (github.com/billyj80/veracrypt), as upstream ships it,
# plus one IceStore start script that gives every install its own login
# password when UI_PASSWORD is blank. Upstream refuses to start with a blank
# password or its change-me example, and makes none itself.
#
# Upstream's image is only tagged latest (it carries VeraCrypt console
# 1.26.31); rebuild this image to pick up a new upstream version.

FROM ghcr.io/billyj80/veracrypt:latest

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
    CMD python3 -c "import socket; socket.create_connection(('127.0.0.1', 8097), 3)" || exit 1

LABEL org.opencontainers.image.title="veracrypt" \
      org.opencontainers.image.description="VeraCrypt volume manager with a per-install login password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
# Upstream's command: dismount every volume when the container stops.
CMD ["bash", "-c", "trap 'veracrypt --text --dismount; exit 0' TERM; python3 /app.py & wait $!"]
