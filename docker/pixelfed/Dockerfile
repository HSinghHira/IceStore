# syntax=docker/dockerfile:1.7
#
# Pixelfed in one container. Upstream runs the web app, Horizon (the
# queue), the scheduler, MySQL and Redis as five containers. Here
# PostgreSQL 17 and Redis come from apt, and the web app, Horizon and the
# scheduler run from Pixelfed's own image's files. aio-init.sh makes the
# app key and the admin password on the first start, and a one-time setup
# job makes the federation actor, the OAuth keys and the admin account.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM ghcr.io/pixelfed/pixelfed:v0.15.2 AS img-web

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

COPY --from=img-web / /opt/rootfs/web/

# Pixelfed's storage folder is a volume; keep the image's files to fill it on the first start.
RUN cp -a /opt/rootfs/web/var/www/html/storage /opt/pixelfed-storage-seed
# Upstream leaves storage/app/public out of its image, and with it the default
# profile pictures (from its repo, storage/app/public/avatars).
COPY avatars/ /opt/pixelfed-storage-seed/app/public/avatars/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="pixelfed" \
      org.opencontainers.image.description="Pixelfed in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=600s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/api/nodeinfo/2.0.json || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
