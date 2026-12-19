# syntax=docker/dockerfile:1.7
#
# LobeHub all-in-one. CI runs ../_common/capture-meta.sh first (it fills ./meta).
# The daily bumper (update-upstream.yml) moves the tags below.
#
# Services inside:
#   postgres   chroot   (the ParadeDB image upstream's compose uses: PostgreSQL 17
#                        with pg_search, pg_cron and pgvector, which LobeHub's
#                        migrations need; its entrypoint makes the database)
#   redis      built-in (Debian's redis-server)
#   rustfs     chroot   (S3 storage for uploaded files, on 127.0.0.1:9000; the
#                        gateway serves its bucket path to browsers)
#   s3init     built-in (one-shot: makes the bucket and its read policy)
#   lobehub    chroot   (the upstream image as-is; runs the migrations, then the server)
#   gateway    built-in (nginx on 8080)
#
# Left out: the agent gateway (Gateway Mode), SearXNG (SEARXNG_URL can point
# at your own) and the optional Elasticsearch.

FROM lobehub/lobehub:2.3.10 AS img-lobehub
# auto-update: keep-major (the first number is the PostgreSQL major version)
FROM paradedb/paradedb:17-v0.28.2 AS img-postgres
FROM rustfs/rustfs:1.1.0 AS img-rustfs

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates curl redis-server nginx supervisor jq util-linux procps openssl tzdata; \
    rm -rf /var/lib/apt/lists/*

# Chroot services: the whole upstream filesystems.
COPY --from=img-lobehub  / /opt/rootfs/lobehub/
COPY --from=img-postgres / /opt/rootfs/postgres/
COPY --from=img-rustfs   / /opt/rootfs/rustfs/

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="lobehub" \
      org.opencontainers.image.description="LobeHub in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
