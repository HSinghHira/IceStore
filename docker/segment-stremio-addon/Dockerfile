# syntax=docker/dockerfile:1.7
#
# Segment Stremio Addon, as upstream ships it, plus one IceStore start script
# that turns on its API key: every install gets its own HASH_API_SEED (made
# on first start, kept in /data/state), so the add-on's catalog and streams
# need the key in the URL.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/worph/segment-stremio-addon:1.3.1

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="segment-stremio-addon" \
      org.opencontainers.image.description="Segment Stremio Addon with a per-install API key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 7000
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["python3", "server.py"]
