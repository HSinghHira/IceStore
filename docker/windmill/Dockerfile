# syntax=docker/dockerfile:1.7
#
# Windmill, as upstream ships it (Debian), run in standalone mode (server
# and one worker in one process), plus:
#   - PostgreSQL 18 (PGDG, the version upstream's compose file uses) and
#     supervisord, so the database upstream runs as a second container lives
#     in the same one;
#   - one IceStore start script that makes the database and its password
#     on the first start (kept in /data).
# Upstream's Caddy edge, extra workers and the LSP container are left out.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/windmill-labs/windmill:1.920.0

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
    apt-get install -y --no-install-recommends postgresql-18 supervisor openssl util-linux procps; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/windmill-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/windmill-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="windmill" \
      org.opencontainers.image.description="Windmill (standalone server and worker) with PostgreSQL inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8000/api/version || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
