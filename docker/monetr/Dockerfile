# syntax=docker/dockerfile:1.7
#
# monetr, as upstream ships it, plus:
#   - PostgreSQL 17 and supervisord, so the database upstream runs as a
#     second container lives in the same one;
#   - one IceStore start script that makes the database password on first
#     start and keeps it, with the database, in /data. monetr keeps its own
#     sign-in keys and uploads in /etc/monetr.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM monetr/monetr:1.23.0

USER root
# Debian 13's own PostgreSQL 17 (the version upstream's compose file uses).
RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-17 supervisor openssl util-linux procps tzdata curl; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/monetr-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/monetr-svc

LABEL org.opencontainers.image.title="monetr" \
      org.opencontainers.image.description="monetr with PostgreSQL inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV MONETR_PG_ADDRESS=127.0.0.1 MONETR_PG_PORT=5432 MONETR_PG_USERNAME=monetr MONETR_PG_DATABASE=monetr \
    MONETR_CACHE_KIND=memory MONETR_STORAGE_ENABLED=true MONETR_STORAGE_PROVIDER=filesystem
EXPOSE 4000
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:4000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
