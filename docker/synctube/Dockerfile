# syntax=docker/dockerfile:1.7
#
# SyncTube for IceStore.
#
# Upstream publishes no image, so it is built here the way upstream's own
# Dockerfile does it (Haxe compiles the server and the client, npm installs
# the one runtime library), from one pinned commit of
# github.com/RblSb/SyncTube (upstream makes no release tags). The start
# script gives the data folder to the app user and starts the server.
#
# To update, change SYNCTUBE_REF below (and x-casaos.version in the compose
# file), bump docker/synctube/VERSION and rebuild.

ARG SYNCTUBE_REF=8e8df1e3491c1852e84cc36b7efdd799040e4290

# Haxe 4.3 is what upstream's Dockerfile uses; 5.x is a new major.
# auto-update: keep-minor
FROM haxe:4.3.7-alpine3.25
ARG SYNCTUBE_REF

RUN apk add --no-cache nodejs npm git su-exec tzdata \
 && addgroup -g 1000 app && adduser -u 1000 -G app -s /bin/sh -D app

ADD https://github.com/RblSb/SyncTube/archive/${SYNCTUBE_REF}.tar.gz /tmp/src.tar.gz
RUN set -eux; \
    mkdir -p /app; \
    tar -xzf /tmp/src.tar.gz -C /app --strip-components=1; \
    rm /tmp/src.tar.gz; \
    cd /app; \
    npm ci --omit=dev; \
    haxelib setup /opt/haxelib; \
    haxelib install all --always; \
    haxe build-all.hxml; \
    rm -rf /opt/haxelib /root/.npm /app/test /app/.github; \
    mkdir -p /app/user; \
    chown -R app:app /app

COPY icestore-init.sh /usr/local/bin/icestore-init
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="synctube" \
      org.opencontainers.image.description="SyncTube built from source, data in /app/user" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

WORKDIR /app
EXPOSE 4200
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:4200/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
