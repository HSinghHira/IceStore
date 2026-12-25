# syntax=docker/dockerfile:1.7
#
# Open Archiver in one container. Upstream runs the app, PostgreSQL,
# Valkey, Meilisearch and Apache Tika as separate containers. Here
# PostgreSQL and Redis come from apt, Meilisearch and the app (frontend,
# API and workers) run from their own images' files, and Tika is left out
# (the app reads attachments itself; TIKA_URL can point at your own).
# aio-init.sh makes the database password, the Meilisearch key, the JWT
# secret and the encryption keys on the first start.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM getmeili/meilisearch:v1.38.2 AS img-meilisearch
FROM logiclabshq/open-archiver:v0.7.0 AS img-app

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

COPY --from=img-meilisearch / /opt/rootfs/meilisearch/
COPY --from=img-app / /opt/rootfs/app/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="open-archiver" \
      org.opencontainers.image.description="Open Archiver in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
