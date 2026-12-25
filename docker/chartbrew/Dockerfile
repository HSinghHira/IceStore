# syntax=docker/dockerfile:1.7
#
# Chartbrew in one container. Upstream runs Chartbrew, MySQL and Redis as
# separate containers, and its start script rebuilds the web app on every
# start and serves it with a package it downloads each time. Here
# PostgreSQL and Redis come from apt, the API runs from the Chartbrew
# image's files, and the web app is built once in the "web" stage below
# and served by the gateway. It talks to the API through the gateway at
# /cbapi/ and uses the browser's own address for share links, so it works
# on any address without a rebuild.
# The API refuses to start in production without an HTTPS address for its
# MCP server, so CB_MCP_PUBLIC_URL gets a stand-in; the MCP server for AI
# tools is not set up here.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM razvanilin/chartbrew:6.0.2 AS img-app

# The web app, built once here instead of on every start. API calls go to
# /cbapi on the same address (the gateway passes them to the API), share
# links use the browser's own address, and Socket.IO is told its path,
# because it would read /cbapi as a namespace.
FROM img-app AS web
WORKDIR /code/client
RUN set -eux; \
    sed -i 's#^export const SITE_HOST = .*#export const SITE_HOST = window.location.origin;#' src/config/settings.template.js; \
    grep -q 'SITE_HOST = window.location.origin' src/config/settings.template.js; \
    sed -i 's#io(API_HOST, {#io(window.location.origin, { path: "/cbapi/socket.io",#' src/modules/socketClient.js; \
    grep -q 'path: "/cbapi/socket.io"' src/modules/socketClient.js; \
    VITE_APP_API_HOST=/cbapi npm run build

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg; \
    install -d /usr/share/keyrings; \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /usr/share/keyrings/pgdg.gpg; \
    echo "deb [signed-by=/usr/share/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt trixie-pgdg main" > /etc/apt/sources.list.d/pgdg.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        postgresql-16 nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates redis-server; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-app / /opt/rootfs/app/
COPY --from=web /code/client/dist/ /opt/rootfs/app/code/client/dist/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="chartbrew" \
      org.opencontainers.image.description="Chartbrew in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
