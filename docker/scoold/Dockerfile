# syntax=docker/dockerfile:1.7
#
# Scoold in one container. Upstream runs the Para backend (with its
# embedded H2 database and Lucene index) and Scoold as two containers.
# Here both run from their own images' files. On the first start Para
# writes its root keys into its config file and Scoold's auto-init reads
# them to make its own Para app and keys; both files live in /data.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM erudikaltd/para:v1.52.3 AS img-para
FROM erudikaltd/scoold:1.71.0 AS img-scoold

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-para / /opt/rootfs/para/
COPY --from=img-scoold / /opt/rootfs/scoold/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="scoold" \
      org.opencontainers.image.description="Scoold in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
