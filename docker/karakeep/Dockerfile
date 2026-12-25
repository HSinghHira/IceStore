# syntax=docker/dockerfile:1.7
#
# Karakeep in one container. Upstream runs the Karakeep app, a headless
# Chrome and Meilisearch as separate containers. Here each runs from its
# own image's files: the web server and the background workers from the
# Karakeep image (without its s6 init), Chrome with its own start script,
# and Meilisearch on 127.0.0.1. aio-init.sh makes the sign-in secret and
# the Meilisearch key on the first start.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM getmeili/meilisearch:v1.55.0 AS img-meili
FROM ghcr.io/karakeep-app/karakeep-chrome:159.0.8154.112-r1 AS img-chrome
FROM ghcr.io/karakeep-app/karakeep:0.36.0 AS img-web

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-meili / /opt/rootfs/meili/
COPY --from=img-chrome / /opt/rootfs/chrome/
COPY --from=img-web / /opt/rootfs/web/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="karakeep" \
      org.opencontainers.image.description="Karakeep in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=240s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/api/health || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
