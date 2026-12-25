# syntax=docker/dockerfile:1.7
#
# plMail, as upstream ships it, plus:
#   - PostgreSQL 18 with pgvector (PGDG; upstream's image already has the PGDG
#     apt source for its pg_dump) and supervisord, so the database upstream
#     runs as a second container lives in the same one;
#   - upstream's own all-in-one mode (APP_ALL_IN_ONE=1, the Unraid setup):
#     `app:work` runs the web server, queue workers, scheduler, push listeners
#     and the Mercure hub as its children;
#   - one IceStore start script that makes the database on first start and
#     keeps everything under /app/var/data and /var/lib/plmail/postgres.
#
# Upstream makes its own secrets (generate-secrets) on first start; they are
# kept in /app/var/data/secrets. The daily bumper moves the tag below.

FROM ghcr.io/karatektus/pl_mail:0.6.0

USER root
# PostgreSQL's major version is pinned (18), so a newer Debian under the
# upstream image never changes the data format.
RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-18 postgresql-18-pgvector supervisor openssl util-linux procps tzdata; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/plmail-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/plmail-svc /usr/local/lib/icestore/credentials.sh

# Upstream's all-in-one mode, with every file it keeps under one folder
# (docs/install/unraid.md), and the bundled database on 127.0.0.1. Set as ENV
# so a `docker exec ... bin/console` sees the same paths.
ENV APP_ALL_IN_ONE=1 \
    APP_STORAGE_DIR=/app/var/data \
    APP_SECRETS_DIR=/app/var/data/secrets \
    APP_SECRETS_FILE=/app/var/data/secrets/generated.env \
    POSTGRES_HOST=127.0.0.1 \
    POSTGRES_USER=app \
    POSTGRES_DB=app \
    POSTGRES_VERSION=18 \
    PLMAIL_PGDATA=/var/lib/plmail/postgres

LABEL org.opencontainers.image.title="plmail" \
      org.opencontainers.image.description="plMail with PostgreSQL inside, in one container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/healthz || exit 1

# The script ends with `exec supervisord`, which runs PostgreSQL and
# upstream's entrypoint.
ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
