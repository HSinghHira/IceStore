# syntax=docker/dockerfile:1.7
#
# Meelo in one container. Upstream runs the server, web app, scanner,
# matcher, transcoder, PostgreSQL, Meilisearch, RabbitMQ and nginx as nine
# containers. Here PostgreSQL 17 comes from apt, every other part runs from
# its own image's files, and the gateway does nginx's job. aio-init.sh
# makes the JWT key, the Meilisearch key, the RabbitMQ password and the
# internal API key on the first start, and writes a default settings.json.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

# auto-update: keep-minor
FROM getmeili/meilisearch:v1.5.1 AS img-meili
# auto-update: keep-minor
FROM rabbitmq:4.3.9-alpine AS img-mq
FROM ghcr.io/zoriya/kyoo_transcoder:5.2.1 AS img-transcoder
FROM arthichaud/meelo-server:v3.13.2 AS img-server
FROM arthichaud/meelo-scanner:v3.13.2 AS img-scanner
FROM arthichaud/meelo-matcher:v3.13.2 AS img-matcher
FROM arthichaud/meelo-front:v3.13.2 AS img-front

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
        postgresql-17 nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-meili / /opt/rootfs/meili/
COPY --from=img-mq / /opt/rootfs/mq/
COPY --from=img-transcoder / /opt/rootfs/transcoder/
COPY --from=img-server / /opt/rootfs/server/
COPY --from=img-scanner / /opt/rootfs/scanner/
COPY --from=img-matcher / /opt/rootfs/matcher/
COPY --from=img-front / /opt/rootfs/front/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="meelo" \
      org.opencontainers.image.description="Meelo in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=600s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
