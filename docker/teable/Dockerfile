# syntax=docker/dockerfile:1.7
#
# Teable, as upstream ships it (Node, Debian), plus:
#   - PostgreSQL 15 (PGDG, the version upstream's standalone compose uses)
#     and Redis from Debian, so the database and cache upstream runs as two
#     more containers live in the same one, under supervisord;
#   - one IceStore start script that gives every install its own
#     SECRET_KEY, database and Redis passwords (made on the first start,
#     kept in /data).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/teableio/teable:release.2026-12-23T13-42-39Z.4470

USER root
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
    apt-get install -y --no-install-recommends postgresql-15 redis-server supervisor openssl util-linux procps; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/teable-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/teable-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="teable" \
      org.opencontainers.image.description="Teable with PostgreSQL and Redis inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:3000/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
