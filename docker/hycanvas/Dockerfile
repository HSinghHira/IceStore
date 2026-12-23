# syntax=docker/dockerfile:1.7
#
# HyCanvas, as upstream ships it, plus:
#   - PostgreSQL 16 (PGDG, the version of upstream's bundled compose file)
#     and supervisord, so the database lives in the same container;
#   - one IceStore start script that makes JWT_SECRET and the database
#     password on first start and keeps them, the database and uploads in
#     /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM hycanvas/hycanvas:0.4.1

USER root
# PostgreSQL's major version is pinned (16), so a newer Debian under the
# upstream image never changes the data format.
RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl gnupg; \
    . /etc/os-release; \
    install -d /usr/share/keyrings; \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /usr/share/keyrings/pgdg.gpg; \
    echo "deb [signed-by=/usr/share/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" > /etc/apt/sources.list.d/pgdg.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-16 supervisor openssl util-linux procps tzdata; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/hycanvas-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/hycanvas-svc

LABEL org.opencontainers.image.title="hycanvas" \
      org.opencontainers.image.description="HyCanvas with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV NODE_ENV=production PORT=8005 DB_AUTO_MIGRATE=true STORAGE_DRIVER=local \
    LOCAL_STORAGE_PATH=/data/storage
EXPOSE 8005
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8005/healthz || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
