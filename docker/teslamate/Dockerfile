# syntax=docker/dockerfile:1.7
#
# TeslaMate, as upstream ships it (Debian trixie), plus:
#   - PostgreSQL 19 (PGDG, the version upstream's compose file uses) and
#     supervisord, so the database upstream runs as a second container lives
#     in the same one;
#   - one IceStore start script that gives every install its own
#     ENCRYPTION_KEY and database password (made on the first start, kept
#     in /data) and makes the database with the cube and earthdistance
#     extensions TeslaMate needs.
# Grafana (upstream's optional dashboards) is not bundled.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM teslamate/teslamate:4.6.0

USER root
# PostgreSQL's major version is pinned (19), so a newer Debian under the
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
    apt-get install -y --no-install-recommends postgresql-19 supervisor openssl util-linux procps; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/teslamate-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/teslamate-svc /usr/local/lib/icestore/credentials.sh

ENV DATABASE_HOST=127.0.0.1 DATABASE_PORT=5432 DATABASE_USER=teslamate DATABASE_NAME=teslamate

LABEL org.opencontainers.image.title="teslamate" \
      org.opencontainers.image.description="TeslaMate with PostgreSQL inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 4000
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:4000/ || exit 1

ENTRYPOINT ["tini", "-s", "--", "/usr/local/bin/icestore-init"]
CMD []
