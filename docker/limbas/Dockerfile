# syntax=docker/dockerfile:1.7
#
# LIMBAS, as upstream ships it (the Apache image), plus:
#   - PostgreSQL 17 and supervisord from Debian, so the database upstream
#     runs as a second container lives in the same one;
#   - one IceStore start script that makes the database password and the
#     admin password on first start (upstream's compose file uses
#     admin / limbas), keeps them in /data and prints the login in a
#     CREDENTIALS box. LIMBAS's own "dependent" folder (config, uploads,
#     extensions, backups) and local assets live in /data too.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM limbas/limbas:7.2.8-php8.3-apache

USER root
# Debian 13's own PostgreSQL 17 (upstream's compose file uses postgres:latest).
RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-17 supervisor openssl util-linux procps tzdata curl; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/limbas-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/limbas-svc /usr/local/lib/icestore/credentials.sh; \
    cd /var/www/html/openlimbas; \
    mv dependent /opt/limbas-dependent.dist; ln -s /data/dependent dependent; \
    mv public/localassets /opt/limbas-localassets.dist; ln -s /data/localassets public/localassets

LABEL org.opencontainers.image.title="limbas" \
      org.opencontainers.image.description="LIMBAS with PostgreSQL inside and per-install passwords" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV LIMBAS_DB_TYPE=postgres LIMBAS_DB_HOST=127.0.0.1 LIMBAS_DB_PORT=5432 \
    LIMBAS_DB_USER=limbas LIMBAS_DB_NAME=openlimbas
EXPOSE 80
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
