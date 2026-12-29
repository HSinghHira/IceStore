# syntax=docker/dockerfile:1.7
#
# Temps in one container. Upstream's docker-compose.release.yml runs
# TimescaleDB, ClickHouse, Temps and two nginx ingress containers. Here:
#   postgres    chroot   (timescale/timescaledb, PostgreSQL 18 with the
#                         timescaledb and vector extensions Temps needs)
#   clickhouse  chroot   (analytics, request logs, metrics and traces)
#   temps       chroot   (upstream's image: console on 127.0.0.1:9000, the
#                         proxy for your deployed apps on 3000 and 3443)
#   gateway     built-in (nginx on 8080 in front of the console)
# Temps runs your apps and databases as sibling containers through the Docker
# socket, on the temps-docker-workloads network the compose file joins.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

FROM ghcr.io/gotempsh/temps:0.1.0-beta.68 AS img-temps
# A new PostgreSQL major needs a dump and restore of existing data.
# auto-update: keep-major
FROM timescale/timescaledb:2.32.3-pg18 AS img-postgres
# Same ClickHouse as upstream's compose. Temps' analytics queries are written
# for it, so it moves only when upstream moves it.
# auto-update: hold
FROM clickhouse/clickhouse-server:26.8.36.3-alpine AS img-clickhouse

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-temps / /opt/rootfs/temps/
# Temps runs the docker CLI for Compose deployments and some builds; on a
# server it uses the host's. Static binaries, so they run in Temps' files.
COPY --from=docker:29.10.2-cli /usr/local/bin/docker /opt/rootfs/temps/usr/local/bin/docker
COPY --from=docker:29.10.2-cli /usr/local/libexec/docker/cli-plugins/ /opt/rootfs/temps/usr/local/libexec/docker/cli-plugins/
COPY --from=img-postgres / /opt/rootfs/postgres/
COPY --from=img-clickhouse / /opt/rootfs/clickhouse/

# Upstream's ClickHouse settings: localhost only, quieter system logs.
COPY clickhouse-config.xml /opt/rootfs/clickhouse/etc/clickhouse-server/config.d/icestore.xml

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="temps" \
      org.opencontainers.image.description="Temps deployment platform in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080 3000 3443
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/readyz || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
