# syntax=docker/dockerfile:1.7
#
# RecipeSage in one container. Upstream's selfhost compose runs a proxy,
# the static frontend, the API, Pushpin (realtime), PostgreSQL and Valkey as
# six containers. Here PostgreSQL 16 and Valkey run from apt, the frontend,
# API and Pushpin run from their own images' files, and the gateway does the
# proxy's job with upstream's routes. aio-init makes the database password
# and the Pushpin signing key per install.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM julianpoy/pushpin:2023-09-17 AS img-pushpin
FROM julianpoy/recipesage-selfhost:static-v4.1.8 AS img-static
FROM julianpoy/recipesage-selfhost:api-v4.1.8 AS img-api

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
        postgresql-16 nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates redis-server; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-pushpin / /opt/rootfs/pushpin/
COPY --from=img-static / /opt/rootfs/static/
COPY --from=img-api / /opt/rootfs/api/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="recipesage" \
      org.opencontainers.image.description="RecipeSage in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/api/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
