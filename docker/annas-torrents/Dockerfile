# syntax=docker/dockerfile:1.7
#
# Anna's Torrents web UI, as upstream ships it, plus one IceStore start script
# that gives every install its own API_TOKEN (upstream refuses its private API
# until one is set) and prints it in the CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/worph/annas-torrents-webui:1.4.0

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="annas-torrents" \
      org.opencontainers.image.description="Anna's Torrents web UI with a per-install API token" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app/backend
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["python3", "-m", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]
