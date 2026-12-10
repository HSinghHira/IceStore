# syntax=docker/dockerfile:1.7
#
# Libredesk, as upstream ships it, plus:
#   - PostgreSQL 17 and Redis (Alpine's packages, the versions upstream's
#     compose file uses) and supervisord, so the database and cache upstream
#     runs as two more containers live in the same one;
#   - one IceStore start script that gives every install its own encryption
#     key, database password and System (admin) password (made on first
#     start, kept in /data) and prints the login in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM libredesk/libredesk:v2.10.0

RUN apk add --no-cache bash postgresql17 postgresql17-contrib postgresql17-client redis supervisor setpriv openssl curl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/libredesk-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/libredesk-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="libredesk" \
      org.opencontainers.image.description="Libredesk with PostgreSQL and Redis inside and a per-install encryption key and admin password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 9000
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:9000/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
