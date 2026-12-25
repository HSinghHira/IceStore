# syntax=docker/dockerfile:1.7
#
# Usertour, as upstream ships it, plus:
#   - PostgreSQL 17, Redis and supervisord from Debian, so the database
#     and cache upstream runs as two more containers live in the same one;
#   - one IceStore start script that makes the database password and the
#     sign-in (JWT) secret on first start (upstream's example is "test")
#     and keeps them, with the database and uploads, in /data.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM usertour/usertour:0.9.10

USER root
# Debian 13's own PostgreSQL 17 (upstream's compose file uses 15; a new
# install starts on 17) and Redis.
RUN set -eux; \
    printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d; chmod +x /usr/sbin/policy-rc.d; \
    mkdir -p /etc/postgresql-common; echo 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf; \
    apt-get update; \
    apt-get install -y --no-install-recommends postgresql-17 redis-server supervisor openssl util-linux procps tzdata curl; \
    rm -rf /var/lib/apt/lists/*

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/usertour-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/usertour-svc

LABEL org.opencontainers.image.title="usertour" \
      org.opencontainers.image.description="Usertour with PostgreSQL and Redis inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV Redis_HOST=127.0.0.1 Redis_PORT=6379 Redis_TLS=false STORAGE_LOCAL_PATH=/data/storage
EXPOSE 80
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
