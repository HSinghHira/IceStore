# syntax=docker/dockerfile:1.7
#
# Gathio all-in-one. CI runs ../_common/capture-meta.sh first (it fills ./meta).
# To bump a version, change the tag on a FROM line below and rebuild.
#
# Services inside (upstream's docker-compose.yml):
#   mongo    chroot   (MongoDB, in place of upstream's mongo:latest)
#   gathio   chroot   (the Gathio web app, 3000)
#   gateway  built-in (nginx on 8080)

# auto-update: keep-minor
FROM mongo:8.0.40 AS img-mongo
FROM ghcr.io/lowercasename/gathio:1.7.1 AS img-gathio

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates curl nginx supervisor jq util-linux procps openssl tzdata; \
    rm -rf /var/lib/apt/lists/*

# Chroot services: the whole upstream filesystems.
COPY --from=img-mongo  / /opt/rootfs/mongo/
COPY --from=img-gathio / /opt/rootfs/gathio/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="gathio" \
      org.opencontainers.image.description="Gathio event pages with MongoDB in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
