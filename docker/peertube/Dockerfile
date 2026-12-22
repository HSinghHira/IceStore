# syntax=docker/dockerfile:1.7
#
# PeerTube for IceStore, in one container: upstream's own image, plus
#   - PostgreSQL 17 (PGDG; upstream's compose uses postgres:17) and
#     redis-server, which upstream runs as two more containers;
#   - supervisord to run the three;
#   - one start script that gives every install its own PeerTube secret,
#     database password and root password (kept in /db), and turns
#     PUBLIC_URL into PeerTube's webserver settings.
# PeerTube serves its own web client, so upstream's nginx container and
# certbot are left out; put a reverse proxy with your domain in front for
# https and federation.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM chocobozzz/peertube:v9.0.1

USER root
# PostgreSQL's major version is pinned (17), so a newer Debian under the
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
    apt-get install -y --no-install-recommends postgresql-17 redis-server supervisor openssl util-linux procps tzdata; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/peertube-svc
COPY guard.mjs /usr/local/lib/icestore/guard.mjs
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/peertube-svc /usr/local/lib/icestore/credentials.sh

# Settings every install shares: the database and Redis live inside.
ENV PEERTUBE_DB_HOSTNAME=127.0.0.1 PEERTUBE_DB_PORT=5432 PEERTUBE_DB_NAME=peertube \
    PEERTUBE_DB_USERNAME=peertube PEERTUBE_DB_SSL=false \
    PEERTUBE_REDIS_HOSTNAME=127.0.0.1 PEERTUBE_REDIS_PORT=6379 \
    PEERTUBE_LISTEN_HOSTNAME=0.0.0.0 PEERTUBE_LISTEN_PORT=9000

LABEL org.opencontainers.image.title="peertube" \
      org.opencontainers.image.description="PeerTube with PostgreSQL and Redis inside and a per-install root password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

VOLUME /db
EXPOSE 9000 7339
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:9000/api/v1/ping || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
