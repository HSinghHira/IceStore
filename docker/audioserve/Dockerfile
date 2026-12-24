# syntax=docker/dockerfile:1.7
#
# audioserve for IceStore: upstream's image (Alpine, amd64 only) plus one
# start script that gives every install its own shared secret (the password
# people type in the web player), made on the first start and kept in /data.
# The start script runs as root so it can fix the owner of the bind-mounted
# data folder ZimaOS makes, then runs audioserve as upstream's user (1000).
#
# Upstream only publishes `latest` and `unstable`, so this follows `latest`;
# rebuild (workflow_dispatch) to pick up a new upstream release.
# auto-update: hold
FROM izderadicka/audioserve:latest

USER root
RUN apk add --no-cache su-exec openssl tzdata
COPY icestore-init.sh /usr/local/bin/icestore-init
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="audioserve" \
      org.opencontainers.image.description="audioserve with a per-install shared secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:3000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["--data-dir", "/data", "--tags", "/audiobooks"]
