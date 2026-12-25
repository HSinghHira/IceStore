# syntax=docker/dockerfile:1.7
#
# Alexandrie in one container. Upstream runs MySQL, an S3 server, the Go
# API and the Nuxt web app as four containers. Here MySQL, the API and the
# web app run from their own images' files; the S3 server is left out
# (uploads are optional and can point at any S3 server). aio-init.sh makes
# the database passwords and the JWT secret on the first start.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

# auto-update: keep-major (stay on the MySQL 8 LTS line upstream uses)
FROM mysql:8.4.13 AS img-mysql
FROM ghcr.io/smaug6739/alexandrie-backend:v8.14.4 AS img-backend
FROM ghcr.io/smaug6739/alexandrie-frontend:v8.14.4 AS img-frontend

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-mysql / /opt/rootfs/mysql/
COPY --from=img-backend / /opt/rootfs/backend/
COPY --from=img-frontend / /opt/rootfs/frontend/

# The API image has no shell; run-svc needs one to change folder.
COPY --from=busybox:1.38.0-musl /bin/busybox /opt/rootfs/backend/bin/sh

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="alexandrie" \
      org.opencontainers.image.description="Alexandrie in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
