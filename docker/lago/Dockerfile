# syntax=docker/dockerfile:1.7
#
# Lago in one container. Upstream runs PostgreSQL with pg_partman, Redis,
# a migration job, the Rails API, the Sidekiq worker, the clock, the web
# app and a PDF service as separate containers. Here PostgreSQL 17 with
# pg_partman and Redis come from apt, the API, worker and clock run from
# the API image's files (the API runs the migrations before it starts),
# and the gateway serves the web app's files. The PDF service is left
# out. aio-init.sh makes the Rails secret, the three encryption keys and
# the RSA key on the first start.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM getlago/api:v1.59.0 AS img-api
FROM getlago/front:v1.59.0 AS img-front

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
        postgresql-17 postgresql-17-partman nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates redis-server; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-api / /opt/rootfs/api/

# The web app is static files; the gateway serves them (env-config.js is
# written by aio-init).
COPY --from=img-front /usr/share/nginx/html /opt/lago-front

# Sidekiq's liveness server is fixed to 8080, the gateway's port here.
RUN sed -i 's/^LIVENESS_PORT = 8080$/LIVENESS_PORT = 8082/' /opt/rootfs/api/app/config/initializers/sidekiq.rb \
 && grep -q 'LIVENESS_PORT = 8082' /opt/rootfs/api/app/config/initializers/sidekiq.rb

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="lago" \
      org.opencontainers.image.description="Lago in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=600s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/health || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
