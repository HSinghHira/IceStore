# syntax=docker/dockerfile:1.7
#
# Kestra, as upstream ships it, plus:
#   - PostgreSQL 18 (PGDG, the version upstream's compose file uses) and
#     supervisord, so the database upstream runs as a second container
#     lives in the same one;
#   - one IceStore start script that makes the database password on first
#     start, keeps it with the database and Kestra's storage in /data, and
#     writes KESTRA_CONFIGURATION like upstream's compose file. Kestra asks
#     for its first admin account on the first visit.
#
# Upstream's compose file also mounts the Docker socket for script tasks
# that run in their own containers; this build does not, so those tasks
# use the Process task runner (they run inside this container).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM kestra/kestra:v2.1.2

USER root
# PostgreSQL's major version is pinned (18), so a newer Debian under the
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
    apt-get install -y --no-install-recommends postgresql-18 supervisor openssl util-linux procps tzdata; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/kestra-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/kestra-svc

LABEL org.opencontainers.image.title="kestra" \
      org.opencontainers.image.description="Kestra with PostgreSQL inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8081/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
