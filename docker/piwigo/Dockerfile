# syntax=docker/dockerfile:1.7
#
# Piwigo, as upstream ships it, plus:
#   - MariaDB, started by the start script before the s6 /init, so the
#     database upstream asks for as a second container lives in this one;
#   - one IceStore start script that gives every install its own database
#     password and secrets (made on first start, kept in /icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM lscr.io/linuxserver/piwigo:16.5.0

RUN apk add --no-cache bash mariadb mariadb-client setpriv openssl curl

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="piwigo" \
      org.opencontainers.image.description="Piwigo with MariaDB inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:80/ || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
