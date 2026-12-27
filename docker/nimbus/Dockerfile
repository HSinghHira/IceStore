# syntax=docker/dockerfile:1.7
#
# Nimbus, as upstream ships it, plus:
#   - PostgreSQL 18 (Alpine's package; upstream's compose file runs it as a
#     second container) and a second supervisord that runs it next to
#     upstream's own start script, so the database lives in the same
#     container, on 127.0.0.1 only;
#   - one IceStore start script that gives every install its own database
#     password (made on first start, kept in /data).
#
# Nimbus makes its own JWT secret and encryption key on first start (in
# /app/backend/uploads/.secrets).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM turboot/nimbus:2.2.0

USER root
RUN apk add --no-cache postgresql18 postgresql18-contrib setpriv openssl bash

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/nimbus-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/nimbus-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="nimbus" \
      org.opencontainers.image.description="Nimbus with PostgreSQL inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD wget -q -O /dev/null http://127.0.0.1:3000/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
