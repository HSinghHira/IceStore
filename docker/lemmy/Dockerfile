# syntax=docker/dockerfile:1.7
#
# Lemmy in one container. Upstream runs the Lemmy server, the web UI,
# pict-rs (images), PostgreSQL and an nginx proxy as separate containers.
# Here PostgreSQL comes from apt, the other three run from their own
# images' files, and the gateway takes the proxy's routes (API, images,
# feeds and federation paths to the server, the rest to the web UI).
# aio-init.sh writes Lemmy's config.hjson on every start from the
# settings, and makes the database password, the pict-rs key and the first
# admin password on the first start.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM asonix/pictrs:0.5.25 AS img-pictrs
FROM dessalines/lemmy:0.19.22 AS img-lemmy
FROM dessalines/lemmy-ui:0.19.22 AS img-ui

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
        postgresql-16 nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-pictrs / /opt/rootfs/pictrs/
COPY --from=img-lemmy / /opt/rootfs/lemmy/
COPY --from=img-ui / /opt/rootfs/ui/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="lemmy" \
      org.opencontainers.image.description="Lemmy in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=240s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/api/v3/site || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
