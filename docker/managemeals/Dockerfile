# syntax=docker/dockerfile:1.7
#
# ManageMeals all-in-one. CI runs ../_common/capture-meta.sh first (it fills ./meta).
# To bump a version, change the tag on a FROM line below and rebuild.
#
# Services inside (upstream's docker-compose.selfhost.yaml, without
# mongo-express):
#   mongo     chroot   (MongoDB 7, upstream's mongo:7, with upstream's mongo-init.js)
#   valkey    built-in (Debian's redis-server, in place of valkey/valkey:8)
#   typesense chroot   (recipe search)
#   scraper   chroot   (imports recipes from web pages, 8000)
#   search    chroot   (copies recipes from MongoDB into Typesense every 3 minutes)
#   api       chroot   (the API, 3000)
#   web       chroot   (the SvelteKit web app, 3001)
#   gateway   built-in (nginx on 8080)
#
# Upstream publishes its own four images only as :latest.

# auto-update: keep-minor (upstream's compose uses mongo:7)
FROM mongo:7.0.50 AS img-mongo
FROM typesense/typesense:28.0 AS img-typesense
FROM ghcr.io/managemeals/manage-meals-scraper:latest AS img-scraper
FROM ghcr.io/managemeals/manage-meals-search-sync:latest AS img-search
FROM ghcr.io/managemeals/manage-meals-api:latest AS img-api
FROM ghcr.io/managemeals/manage-meals-web:latest AS img-web

FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates curl redis-server nginx supervisor jq util-linux procps openssl tzdata; \
    rm -rf /var/lib/apt/lists/*

# Chroot services: the whole upstream filesystems.
COPY --from=img-mongo     / /opt/rootfs/mongo/
COPY --from=img-typesense / /opt/rootfs/typesense/
COPY --from=img-scraper   / /opt/rootfs/scraper/
COPY --from=img-search    / /opt/rootfs/search/
COPY --from=img-api       / /opt/rootfs/api/
COPY --from=img-web       / /opt/rootfs/web/

# Upstream's collection and index setup, run by the mongo image's entrypoint
# when the database is new.
ADD https://raw.githubusercontent.com/managemeals/manage-meals-api/dc86f9bd5dd83021c2d0df7a548beaf7ef652c4f/mongo-init.js \
    /opt/rootfs/mongo/docker-entrypoint-initdb.d/mongo-init.js
RUN chmod 644 /opt/rootfs/mongo/docker-entrypoint-initdb.d/mongo-init.js

COPY meta/ /opt/meta/
COPY aio-init.sh /usr/local/bin/aio-init
COPY run-svc.sh /usr/local/bin/run-svc
COPY supervisord.conf /etc/supervisor/aio.conf
COPY nginx.conf.tpl /etc/nginx/aio.conf.tpl
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/aio-init /usr/local/bin/run-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="managemeals" \
      org.opencontainers.image.description="ManageMeals recipe manager in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

ENTRYPOINT ["/usr/local/bin/aio-init"]
