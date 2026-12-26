# syntax=docker/dockerfile:1.7
#
# Langfuse in one container. Upstream runs the web app, the worker,
# PostgreSQL, ClickHouse, Redis and MinIO as six containers. Here
# PostgreSQL and Redis come from apt, and ClickHouse, RustFS (in place of
# MinIO), the web app and the worker run from their own images' files.
# The S3 bucket is served on PUBLIC_URL/lf-media/ through the gateway, so
# browsers and SDKs can upload media with pre-signed links. aio-init.sh
# makes every password and key on the first start, and the first user,
# organization and project come from Langfuse's own headless setup.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM clickhouse/clickhouse-server:26.12.8.12 AS img-clickhouse
FROM rustfs/rustfs:1.1.0 AS img-rustfs
FROM langfuse/langfuse:4.105.0 AS img-web
FROM langfuse/langfuse-worker:4.105.0 AS img-worker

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
        postgresql-17 nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates redis-server; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-clickhouse / /opt/rootfs/clickhouse/
COPY --from=img-rustfs / /opt/rootfs/rustfs/
COPY --from=img-web / /opt/rootfs/web/
COPY --from=img-worker / /opt/rootfs/worker/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="langfuse" \
      org.opencontainers.image.description="Langfuse in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=600s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/api/public/health || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
