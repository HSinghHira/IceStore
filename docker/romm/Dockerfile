# syntax=docker/dockerfile:1.7
#
# RomM, as upstream ships it, plus:
#   - MariaDB, started by the start script before upstream's s6 /init, so
#     the database upstream runs as a second container lives in this one;
#   - one IceStore start script that gives every install its own database
#     password and secrets (made on first start, kept in /romm/icestore).
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM rommapp/romm:5.4.1

RUN apk add --no-cache bash mariadb mariadb-client setpriv openssl curl

COPY icestore-init.sh /usr/local/bin/icestore-init
# Shared helpers (docker/_common; built with --build-context common=docker/_common).
COPY --from=common lib.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init

LABEL org.opencontainers.image.title="romm" \
      org.opencontainers.image.description="RomM with MariaDB inside and per-install secrets" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 8080
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -o /dev/null http://127.0.0.1:8080/api/heartbeat || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
