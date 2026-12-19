# syntax=docker/dockerfile:1.7
#
# PatchMon all-in-one. CI runs ../_common/capture-meta.sh first (it fills ./meta).
# The daily bumper (update-upstream.yml) keeps the FROM lines current.
#
# Services inside:
#   postgres   built-in (PGDG postgresql-17, same major as upstream's postgres:17-alpine)
#   redis      built-in (Debian's redis-server: BullMQ-style job queues and agent presence)
#   guacd      chroot   (Apache Guacamole daemon for in-browser RDP, on 127.0.0.1:4822)
#   patchmon   native   (the static Go server on 3000: API, web app and agent
#                        downloads; runs its own database migrations on start)
#   gateway    built-in (nginx on 8080)

FROM ghcr.io/patchmon/patchmon-server:2.1.8 AS img-patchmon
FROM guacamole/guacd:1.6.0 AS img-guacd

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
        postgresql-17 redis-server nginx supervisor jq util-linux procps openssl tzdata; \
    rm -rf /var/lib/apt/lists/*

# Native service: PatchMon's server is a static Go binary (CGO off), so it runs
# straight on this base image from /app, with the agent binaries and the
# compliance (SCAP) content it serves.
COPY --from=img-patchmon /app/ /app/

# Chroot service: the whole guacd image (Alpine with FreeRDP and its libraries).
COPY --from=img-guacd / /opt/rootfs/guacd/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="patchmon" \
      org.opencontainers.image.description="PatchMon Linux patch management in a single container" \
      org.opencontainers.image.licenses="AGPL-3.0" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/health || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
