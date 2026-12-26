# syntax=docker/dockerfile:1.7
#
# Calagopus Panel, as upstream ships it, plus:
#   - PostgreSQL 18 (Alpine's package) and supervisord, so the database
#     upstream runs as a second container lives in the same one;
#   - one IceStore start script that gives every install its own
#     APP_ENCRYPTION_KEY and database password (made on first start, kept
#     in /data).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM calagopus/panel:1.2.11

USER root
RUN apk add --no-cache postgresql18 postgresql18-contrib postgresql18-client supervisor setpriv openssl tzdata bash

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/calagopus-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/calagopus-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="calagopus" \
      org.opencontainers.image.description="Calagopus Panel with PostgreSQL inside and a per-install encryption key" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8000
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:8000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
