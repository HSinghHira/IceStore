# syntax=docker/dockerfile:1.7
#
# OpenSearch in one container. Upstream's compose runs OpenSearch and
# OpenSearch Dashboards as two containers. Here both run from their own
# images' files, OpenSearch listens on 127.0.0.1 only (a single node, so no
# vm.max_map_count change is needed), and the gateway serves Dashboards on
# 8080 and the REST API on 9201 over plain http. aio-init makes the admin
# password, the Dashboards system user password and the Dashboards cookie
# password per install; a small job puts the system user password in place
# and removes the demo users with a known password.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM opensearchproject/opensearch:3.10.1 AS img-os
FROM opensearchproject/opensearch-dashboards:3.10.0 AS img-dash

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-os / /opt/rootfs/os/
COPY --from=img-dash / /opt/rootfs/dash/
COPY os-setup.sh /opt/rootfs/os/usr/local/bin/icestore-os-setup

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="opensearch" \
      org.opencontainers.image.description="OpenSearch in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=600s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/app/login || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
