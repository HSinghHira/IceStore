# syntax=docker/dockerfile:1.7
#
# LiteLLM all-in-one: the LiteLLM proxy (API gateway and admin UI) with
# PostgreSQL 16 inside, as upstream's litellm/deploy/compose/docker-compose.yml
# runs them (postgres:16 + the litellm image). CI runs
# ../_common/capture-meta.sh first (it fills ./meta).
#   docker buildx build --build-context common=docker/_common docker/litellm
# To bump a version, change the tag on the FROM line below and rebuild.

FROM ghcr.io/berriai/litellm:v1.115.0 AS img-litellm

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
        postgresql-16 nginx supervisor jq util-linux procps openssl tzdata; \
    rm -rf /var/lib/apt/lists/*

# The LiteLLM image (Wolfi, Python venv, Prisma engines) runs as a chroot.
COPY --from=img-litellm / /opt/rootfs/litellm/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="litellm" \
      org.opencontainers.image.description="LiteLLM proxy with PostgreSQL in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/health/liveliness || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
