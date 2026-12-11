# syntax=docker/dockerfile:1.7
#
# ComposeBastion, as upstream ships it, plus:
#   - PostgreSQL 16 and Redis (Alpine's packages, the versions upstream's
#     compose file uses) and supervisord, so the database, cache and worker
#     upstream runs as more containers live in the same one;
#   - one IceStore start script that gives every install its own APP_SECRET
#     and database password (made on first start, kept in /data).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/composebastion-admin/composebastion-app:1.2.0

USER root
# Naming libcrypto3/libssl3 without a version drops upstream's exact pins, so
# apk can pick versions PostgreSQL agrees with.
RUN apk add --no-cache libcrypto3 libssl3 bash postgresql16 postgresql16-contrib postgresql16-client redis supervisor setpriv curl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/composebastion-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/composebastion-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="composebastion" \
      org.opencontainers.image.description="ComposeBastion with PostgreSQL, Redis and the worker inside and a per-install secret" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

ENV AIO_CRED_FILE=/tmp/icestore-credentials
EXPOSE 8080
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/api/health/ready || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
