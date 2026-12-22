# syntax=docker/dockerfile:1.7
#
# Headstarr for IceStore. Upstream publishes no image, so it is built here
# from one release tag of github.com/Headstarr/Headstarr the way upstream's
# own Dockerfile does it (Node plus the source; it has no npm packages).
#
# Headstarr reads one JSON config file. icestore-init.sh turns the app
# settings (qBittorrent, Radarr, Sonarr and Jellyfin addresses and keys)
# into that file on every start, so nothing has to be edited by hand; a
# headstarr.config.json written by the person themselves is left alone.
#
# To update, change HEADSTARR_REF below (and x-casaos.version in the
# compose file), bump docker/headstarr/VERSION and rebuild.

ARG HEADSTARR_REF=v0.3.0

# Upstream builds on node:22-alpine.
# auto-update: keep-major
FROM node:22.24.0-alpine
ARG HEADSTARR_REF

RUN apk add --no-cache setpriv tzdata

ADD https://github.com/Headstarr/Headstarr/archive/refs/tags/${HEADSTARR_REF}.tar.gz /tmp/src.tar.gz
RUN set -eux; \
    mkdir -p /tmp/src /app; \
    tar -xzf /tmp/src.tar.gz -C /tmp/src --strip-components=1; \
    cp -a /tmp/src/package.json /tmp/src/src /tmp/src/LICENSE /app/; \
    test -f /app/src/index.js; \
    rm -rf /tmp/src /tmp/src.tar.gz; \
    chmod -R a+rX /app

WORKDIR /app
ENV NODE_ENV=production HEADSTARR_CONFIG=/config/headstarr.config.json

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY icestore-start.mjs /usr/local/lib/icestore/start.mjs
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="headstarr" \
      org.opencontainers.image.description="Headstarr: watch in Jellyfin while Radarr and Sonarr downloads are still running" \
      org.opencontainers.image.version="${HEADSTARR_REF}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

VOLUME /config
EXPOSE 8097
HEALTHCHECK --interval=60s --timeout=5s --start-period=30s \
  CMD wget -qO- http://127.0.0.1:8097/health >/dev/null || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "/usr/local/lib/icestore/start.mjs"]
