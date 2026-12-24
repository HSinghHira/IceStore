# syntax=docker/dockerfile:1.7
#
# AirBridge for IceStore. Upstream publishes no image, so it is built here
# from one release tag of github.com/ursishant/airbridge, the way upstream's
# Docker files on main do it (frontend bundle, production server packages,
# Node on Alpine with OpenSSL for the self-signed HTTPS mode), in one stage.
# Those Docker files came after v1.1.0, so the tag itself has none.
#
# The app runs with host networking (it only accepts browser requests whose
# address is one of the machine's own), so it listens on 7448 (http) and
# 7449 (https) instead of upstream's 5050 and 5443.
#
# To update, change AIRBRIDGE_REF below (and x-casaos.version in the compose
# file), bump docker/airbridge/VERSION and rebuild.

ARG AIRBRIDGE_REF=v1.1.0

# Node 22 LTS; upstream tests on 20 and 22.
# auto-update: keep-major
FROM node:22.24.0-alpine3.25
ARG AIRBRIDGE_REF

RUN apk add --no-cache openssl setpriv tzdata curl

ADD https://github.com/ursishant/airbridge/archive/refs/tags/${AIRBRIDGE_REF}.tar.gz /tmp/airbridge.tar.gz
RUN set -eux; \
    mkdir -p /tmp/src /app; \
    tar -xzf /tmp/airbridge.tar.gz -C /tmp/src --strip-components=1; \
    cd /tmp/src/frontend; \
    npm ci --ignore-scripts --no-audit --no-fund; \
    npm run build; \
    cd /tmp/src/server; \
    npm ci --omit=dev --ignore-scripts --no-audit --no-fund; \
    test -f public/index.html; \
    cp /tmp/src/package.json /tmp/src/LICENSE /app/; \
    cp -a /tmp/src/server /app/server; \
    rm -rf /tmp/src /tmp/airbridge.tar.gz /root/.npm /root/.cache; \
    chown -R node:node /app

WORKDIR /app

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

# Upstream's settings, plus: no mDNS (ZimaOS already answers for its own
# .local name, and two answers for one name confuse phones), no browser
# opening and no self-updater (it only works in the standalone download).
ENV NODE_ENV=production \
    AUTO_OPEN=false \
    AIRBRIDGE_NO_AUTO_OPEN=1 \
    AIRBRIDGE_DISABLE_AUTO_UPDATE=1 \
    DISABLE_MDNS=1 \
    PORT=7448 \
    HTTPS_PORT=7449 \
    AIRBRIDGE_DATA_DIR=/data/config \
    AIRBRIDGE_UPLOADS_DIR=/data/uploads \
    AIRBRIDGE_SSL_DIR=/data/ssl

LABEL org.opencontainers.image.title="airbridge" \
      org.opencontainers.image.description="AirBridge local file, folder and clipboard sharing, built from upstream source" \
      org.opencontainers.image.version="${AIRBRIDGE_REF}" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 7448 7449
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD curl -fsS -o /dev/null "http://127.0.0.1:${PORT:-7448}/api/info" || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["node", "server/index.js"]
