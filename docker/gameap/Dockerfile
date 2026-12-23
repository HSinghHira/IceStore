# syntax=docker/dockerfile:1.7
#
# GameAP, as upstream ships it, plus:
#   - PostgreSQL 17 and Redis (Alpine's packages; upstream's compose file
#     runs postgres:17-alpine and redis:7-alpine as two more containers),
#     started by supervisord;
#   - one IceStore start script that makes ENCRYPTION_KEY, AUTH_SECRET, the
#     database password and the first admin password on first start, keeps
#     them in /data and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM gameap/gameap:4.5.11

USER root
RUN apk add --no-cache postgresql17 postgresql17-contrib postgresql17-client redis \
      supervisor setpriv openssl tzdata bash sed curl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/gameap-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/gameap-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="gameap" \
      org.opencontainers.image.description="GameAP with PostgreSQL and Redis inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV HTTP_HOST=0.0.0.0 HTTP_PORT=8025 DATABASE_DRIVER=postgres \
    CACHE_DRIVER=redis CACHE_REDIS_ADDR=127.0.0.1:6379 \
    FILES_DRIVER=local FILES_LOCAL_BASE_PATH=/data/files
EXPOSE 8025 31718
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null --max-time 8 http://127.0.0.1:8025/api/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
