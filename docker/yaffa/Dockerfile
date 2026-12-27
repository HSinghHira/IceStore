# syntax=docker/dockerfile:1.7
#
# YAFFA, as upstream ships it, plus:
#   - MariaDB and Redis from Debian and one IceStore supervisord, so the
#     database, cache and scheduler that upstream runs as three more
#     containers live in the same one;
#   - one IceStore start script that makes the database password on first
#     start and keeps it, with the database, in /data. YAFFA makes and
#     keeps its own APP_KEY in its storage folder (/data/storage).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM kantorge/yaffa:v4.10.0

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends mariadb-server redis-server openssl util-linux procps tzdata; \
    rm -rf /var/lib/apt/lists/* /var/lib/mysql/*; \
    mv /var/www/html/storage /var/www/storage.dist; \
    ln -s /data/storage /var/www/html/storage

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/yaffa-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/yaffa-svc

LABEL org.opencontainers.image.title="yaffa" \
      org.opencontainers.image.description="YAFFA with MariaDB, Redis and the scheduler inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV DB_CONNECTION=mysql DB_HOST=127.0.0.1 DB_PORT=3306 DB_DATABASE=yaffa DB_USERNAME=yaffa \
    REDIS_HOST=127.0.0.1 REDIS_PORT=6379 CACHE_STORE=redis QUEUE_CONNECTION=redis \
    SESSION_DRIVER=redis LOG_STACK=stderr
EXPOSE 80
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
