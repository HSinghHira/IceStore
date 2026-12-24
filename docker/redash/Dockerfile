# syntax=docker/dockerfile:1.7
#
# Redash, as upstream ships it (Python, Debian), plus:
#   - PostgreSQL 17 (PGDG, the version upstream's setup pins) and Redis
#     from Debian, so the database and queue upstream runs as more
#     containers live in the same one;
#   - supervisord running Redash's server, scheduler and one RQ worker for
#     every queue (upstream runs them as four containers);
#   - one IceStore start script that gives every install its own cookie
#     secret, secret key, database and Redis passwords (made on the first
#     start, kept in /data) and creates or upgrades the tables.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM redash/redash:26.9.0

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
    apt-get install -y --no-install-recommends postgresql-17 redis-server supervisor openssl util-linux procps; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/redash-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/redash-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="redash" \
      org.opencontainers.image.description="Redash with PostgreSQL, Redis and workers inside" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 5000
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:5000/ping || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
