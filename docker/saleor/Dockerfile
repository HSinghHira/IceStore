# syntax=docker/dockerfile:1.7
#
# Saleor in one container. Upstream runs the API, the Celery worker, the
# dashboard, PostgreSQL and Redis (Valkey) as separate containers. Here
# PostgreSQL 17 and Redis come from apt, the API and worker run from the
# API image's files (the API migrates the database and makes the first
# admin before it starts), and the gateway serves the dashboard's files and
# the product images. aio-init.sh makes the Django secret, the RSA key and
# the admin password on the first start.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM ghcr.io/saleor/saleor:3.23.56 AS img-api
FROM ghcr.io/saleor/saleor-dashboard:3.23.47 AS img-dashboard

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

COPY --from=img-api / /opt/rootfs/api/

# The dashboard is static files; the gateway serves them, and it calls
# the API on the same address the browser used.
COPY --from=img-dashboard /app/dashboard /opt/saleor-dashboard
RUN sed -i 's#API_URL: "http://localhost:8000/graphql/"#API_URL: window.location.origin + "/graphql/"#' /opt/saleor-dashboard/index.html \
 && grep -q 'window.location.origin + "/graphql/"' /opt/saleor-dashboard/index.html

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="saleor" \
      org.opencontainers.image.description="Saleor in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=600s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/health/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
