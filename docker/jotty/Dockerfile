# syntax=docker/dockerfile:1.7
#
# jotty·page, as upstream ships it, plus one IceStore start script. Upstream's
# entrypoint only hands /app/data, /app/config and the cache to PUID:PGID
# when they differ from 1000:1000. On ZimaOS they are usually 1000:1000 and
# the bind folders ZimaOS makes are owned by root, so jotty could not write
# them. The script gives them to PUID:PGID first, then runs upstream's
# entrypoint unchanged.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/fccview/jotty:1.30.0

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="jotty" \
      org.opencontainers.image.description="jotty·page with data folders owned by PUID:PGID" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "server.js"]
