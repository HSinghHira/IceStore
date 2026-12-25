# syntax=docker/dockerfile:1.7
#
# BookLogr in one container. Upstream runs the API and the web app as
# separate containers, and the web app calls the API at an address you
# set. Here both run from their own images' files, the gateway sends /v1/
# to the API and everything else to the web app, so the web app calls the
# API on its own address. aio-init.sh makes the sign-in secret on the
# first start.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM mozzo/booklogr:v1.12.0 AS img-api
FROM mozzo/booklogr-web:v1.12.0 AS img-web

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-api / /opt/rootfs/api/
COPY --from=img-web / /opt/rootfs/web/
# The web app calls the API at a fixed address (BL_API_ENDPOINT, filled
# in at start). The gateway serves the API on the same address as the
# web app, so the web app uses the address the browser opened instead;
# the build fails if upstream renames the placeholder.
RUN grep -rlq '`BL_API_ENDPOINT`' /opt/rootfs/web/usr/share/nginx/html/assets \
 && find /opt/rootfs/web/usr/share/nginx/html/assets -name '*.js' -exec sed -i 's|`BL_API_ENDPOINT`|location.origin+`/`|g' {} + \
 && ! grep -rq 'BL_API_ENDPOINT' /opt/rootfs/web/usr/share/nginx/html/assets

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="booklogr" \
      org.opencontainers.image.description="BookLogr in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=240s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
