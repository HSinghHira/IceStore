# syntax=docker/dockerfile:1.7
#
# Discourse, from upstream's discourse/discourse image (web, Sidekiq and
# nginx under runit, built by discourse_docker's launcher as "web_only"),
# plus what the standard install adds and that image leaves out: PostgreSQL
# with pgvector and Redis, as two more runit services keeping their data in
# /shared. One IceStore start script sets the hostname from PUBLIC_URL and
# makes the first admin's password; a one-shot runit service makes that
# admin once the app is up and keeps the port setting in step.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM discourse/discourse:2026.7.7

# PostgreSQL ${PG_MAJOR} and pgvector from PGDG (already set up in the base
# image) and Redis, without the default cluster Debian would make.
RUN set -eux; \
    mkdir -p /etc/postgresql-common; \
    echo "create_main_cluster = false" > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        "postgresql-${PG_MAJOR}" "postgresql-contrib-${PG_MAJOR}" "postgresql-${PG_MAJOR}-pgvector" redis-server; \
    rm -rf /var/lib/apt/lists/*

COPY service/postgres/run /etc/service/postgres/run
COPY service/redis/run /etc/service/redis/run
COPY service/icestore-setup/run /etc/service/icestore-setup/run
COPY setup.rb /usr/local/lib/icestore/setup.rb
COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/

# Unicorn waits for both (the web template leaves "# redis" and "# postgres"
# marks for this), and runit stops them last on shutdown.
RUN set -eux; \
    chmod +x /etc/service/postgres/run /etc/service/redis/run /etc/service/icestore-setup/run \
             /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh; \
    sed -i -e 's/^[[:space:]]*# redis[[:space:]]*$/sv start redis || exit 1/' \
           -e 's/^[[:space:]]*# postgres[[:space:]]*$/sv start postgres || exit 1/' /etc/service/unicorn/run; \
    grep -q '^sv start postgres' /etc/service/unicorn/run; \
    grep -q '^sv start redis' /etc/service/unicorn/run; \
    mkdir -p /etc/runit/3.d; \
    printf '#!/bin/bash\nsv stop redis\n' > /etc/runit/3.d/90-redis; \
    printf '#!/bin/bash\nsv stop postgres\n' > /etc/runit/3.d/99-postgres; \
    chmod +x /etc/runit/3.d/90-redis /etc/runit/3.d/99-postgres

LABEL org.opencontainers.image.title="discourse" \
      org.opencontainers.image.description="Discourse with PostgreSQL and Redis in a single container" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD ["/sbin/boot"]
