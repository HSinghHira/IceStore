# syntax=docker/dockerfile:1.7
#
# Ziit in one container. Upstream runs Ziit and a TimescaleDB PostgreSQL as
# separate containers. Here both run from their own images' files: the
# TimescaleDB image with its own entrypoint on 127.0.0.1, and Ziit behind
# the nginx gateway. aio-init.sh makes the database password, the token key
# and the admin key on the first start.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM timescale/timescaledb:2.32.3-pg17 AS img-postgres
FROM ghcr.io/0pandadev/ziit:v1.3.5 AS img-ziit

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-postgres / /opt/rootfs/postgres/
COPY --from=img-ziit / /opt/rootfs/ziit/
# The Ziit image has no shell; run-svc.sh starts every service with
# /bin/sh, so a static busybox sh is added to its folder.
COPY --from=busybox:1.38.0-musl /bin/busybox /opt/rootfs/ziit/bin/sh

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="ziit" \
      org.opencontainers.image.description="Ziit in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=240s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
