# syntax=docker/dockerfile:1.7
#
# ArchivesSpace in one container. Upstream runs ArchivesSpace, MySQL, Solr
# and an nginx proxy as four containers. Here MySQL 8.4 (the official image
# with its own entrypoint), Solr (ArchivesSpace's own Solr image) and
# ArchivesSpace run from their own images' files, and the gateway does the
# proxy's job. aio-init.sh makes the database passwords, the cookie and
# system user secrets, and the admin password; a one-time setup job puts the
# admin password in place of upstream's admin/admin.
#
# CI runs ../_common/capture-meta.sh first (it fills ./meta). The daily
# bumper (update-upstream.yml) moves the tags below.

# auto-update: keep-major
FROM mysql:8.4.13 AS img-mysql
FROM archivesspace/solr:4.2.1 AS img-solr
FROM archivesspace/archivesspace:4.2.1 AS img-app

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        nginx supervisor jq util-linux procps openssl tzdata curl ca-certificates; \
    rm -rf /var/lib/apt/lists/*

COPY --from=img-mysql / /opt/rootfs/mysql/
COPY --from=img-solr / /opt/rootfs/solr/
COPY --from=img-app / /opt/rootfs/app/
COPY admin-setup.sh /opt/rootfs/app/usr/local/bin/icestore-admin-setup

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="archivesspace" \
      org.opencontainers.image.description="ArchivesSpace in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=900s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
