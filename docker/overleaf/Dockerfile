# syntax=docker/dockerfile:1.7
#
# Overleaf Community Edition, as upstream ships it (sharelatex/sharelatex:
# web, real-time, CLSI, history and the other Overleaf services, nginx and
# cron under phusion's my_init and runit), plus what upstream runs next to
# it in separate containers:
#   - MongoDB 8.0 (the mongod and mongosh binaries from the official mongo
#     image, which is Ubuntu 24.04 like Overleaf's), as a one-node replica
#     set "overleaf" on 127.0.0.1, which Overleaf requires;
#   - Redis (Ubuntu's redis-server) on 127.0.0.1;
#   - icestore-start, which makes this install's secrets (kept in the data
#     folder), turns PUBLIC_URL into OVERLEAF_SITE_URL, starts MongoDB and
#     Redis, sets up the replica set, prints the CREDENTIALS box and then
#     runs upstream's /sbin/my_init.
#
# MongoDB and Redis start before my_init, because Overleaf's own start-up
# steps (/etc/my_init.d/500_check_db_access.sh, 900_run_web_migrations.sh)
# need both before runit starts anything.
#
# Upstream only publishes amd64 images, so this one is amd64 only too.
# The daily bumper (update-upstream.yml) moves the two tags below.

# auto-update: keep-minor (Overleaf's toolkit pins MongoDB 8.0)
FROM mongo:8.0.40 AS img-mongo

FROM sharelatex/sharelatex:6.3.4

RUN set -eux; \
    apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        redis-server openssl libcurl4t64 liblzma5; \
    apt-get clean; rm -rf /var/lib/apt/lists/*; \
    id mongodb >/dev/null 2>&1 || useradd --system --no-create-home --home-dir /nonexistent \
        --shell /usr/sbin/nologin mongodb; \
    mkdir -p /usr/local/lib/icestore

COPY --from=img-mongo /usr/bin/mongod /usr/bin/mongosh /usr/local/bin/
# Fail the build if mongod misses a library on this base.
RUN set -eux; \
    ! ldd /usr/local/bin/mongod | grep -q 'not found'; \
    mongod --version | head -n 1

COPY icestore-start.sh /usr/local/bin/icestore-start
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-start /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="overleaf" \
      org.opencontainers.image.description="Overleaf Community Edition with MongoDB and Redis inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
HEALTHCHECK --interval=30s --timeout=10s --start-period=300s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/status || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-start"]
CMD []
