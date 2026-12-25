# syntax=docker/dockerfile:1.7
#
# FeatBit in one container. Upstream runs the web app, the API server, the
# evaluation server and PostgreSQL as four containers. Here PostgreSQL
# comes from apt, the two .NET servers run from their own images' files,
# and the gateway serves the web app's files. aio-init.sh makes the JWT
# key and the admin password on the first start, and applies upstream's
# SQL scripts (fetched for the API image's version) that are not applied yet.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM featbit/featbit-api-server:6.1.5 AS img-api
FROM featbit/featbit-evaluation-server:6.1.5 AS img-eval
FROM featbit/featbit-ui:6.1.5 AS img-ui

# The API image knows its own version; the schema scripts below follow it.
FROM img-api AS env-api
USER root
RUN echo "$VERSION" > /tmp/featbit-version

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

COPY --from=img-api / /opt/rootfs/api/
COPY --from=img-eval / /opt/rootfs/eval/

# The web app is static files; the gateway serves them. env.js is
# written by aio-init so the app calls this same address.
COPY --from=img-ui /usr/share/nginx/featbit /opt/featbit-ui

# Upstream ships its database schema as SQL scripts in the source tree,
# not in an image; fetch the ones for the API image's version.
COPY --from=env-api /tmp/featbit-version /tmp/featbit-version
RUN set -eux; \
    mkdir -p /opt/featbit-sql; \
    curl -fsSL "https://codeload.github.com/featbit/featbit/tar.gz/refs/tags/$(cat /tmp/featbit-version)" \
      | tar xz -C /opt/featbit-sql --strip-components=4 --wildcards '*/infra/postgresql/docker-entrypoint-initdb.d/*.sql'; \
    sed -i '/^create database featbit;/d' /opt/featbit-sql/v0.0.0.sql; \
    ls /opt/featbit-sql/v0.0.0.sql

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="featbit" \
      org.opencontainers.image.description="FeatBit in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/health/liveness || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
