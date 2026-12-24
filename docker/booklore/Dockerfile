# syntax=docker/dockerfile:1.7
#
# BookLore, as upstream ships it, plus:
#   - MariaDB and supervisord, so the database upstream runs as a second
#     container lives in the same one;
#   - one IceStore start script that gives every install its own database
#     password and secrets (made on first start, kept in /icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM ghcr.io/booklore-app/booklore:v2.4.0

RUN apk add --no-cache bash mariadb mariadb-client supervisor setpriv openssl curl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/booklore-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/booklore-svc

LABEL org.opencontainers.image.title="booklore" \
      org.opencontainers.image.description="BookLore with MariaDB inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 6060
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:6060/api/v1/healthcheck || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
