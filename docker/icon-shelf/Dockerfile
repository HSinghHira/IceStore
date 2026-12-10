# syntax=docker/dockerfile:1.7
#
# Icon Shelf, built from one pinned commit of github.com/billyj80/icon-shelf
# (upstream's own image only has a moving `latest` tag), plus one IceStore
# start script that gives every install its own sign-in password (upstream
# refuses to start without one of 12+ characters).
#
# To update: change ICON_SHELF_COMMIT below, and x-casaos.version (the
# version in upstream's package.json) in Apps/icon-shelf/docker-compose.yml.

ARG ICON_SHELF_COMMIT=f72dfbc9c0049742445ca9be74d5b0fb991f48d0

# Same base as upstream's Dockerfile (node:22-alpine), pinned.
# auto-update: keep-major
FROM node:22.24.0-alpine

ARG ICON_SHELF_COMMIT
ADD https://github.com/billyj80/icon-shelf/archive/${ICON_SHELF_COMMIT}.tar.gz /tmp/src.tar.gz

WORKDIR /app
# ghostscript: EPS previews; libjxl-tools: JPEG XL previews (as upstream).
RUN set -eux; \
    apk add --no-cache ghostscript libjxl-tools; \
    mkdir -p /tmp/src; \
    tar -xzf /tmp/src.tar.gz -C /tmp/src --strip-components=1; \
    cp /tmp/src/package.json ./; \
    cp -r /tmp/src/server /tmp/src/public ./; \
    test -f server/index.js; \
    npm install --omit=dev --no-audit --no-fund; \
    npm cache clean --force; \
    rm -rf /tmp/src /tmp/src.tar.gz

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

ENV PORT=3000 ICON_DIR=/icons
EXPOSE 3000

LABEL org.opencontainers.image.title="icon-shelf" \
      org.opencontainers.image.description="Icon Shelf with a per-install sign-in password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "server/index.js"]
