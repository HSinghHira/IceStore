# syntax=docker/dockerfile:1.7
#
# TeamPass, as upstream ships it, plus:
#   - MariaDB and an outer supervisord, so the database upstream runs as a
#     second container lives in the same one;
#   - one IceStore start script that gives every install its own database
#     password (made on first start, kept in /icestore) and prints the
#     database details the web installer asks for in a CREDENTIALS box.
#
# The daily bumper (update-upstream.yml) moves the tag below.

FROM teampass/teampass:3.2.5.2

USER root
RUN apk add --no-cache bash mariadb mariadb-client supervisor setpriv openssl

COPY icestore-init.sh /usr/local/bin/icestore-init
COPY svc.sh /usr/local/bin/teampass-svc
COPY supervisord.conf /etc/supervisor/icestore.conf
# Shared helpers and the CREDENTIALS banner (docker/_common; built with
# --build-context common=docker/_common).
COPY --from=common lib.sh credentials.sh /usr/local/lib/icestore/
RUN chmod +x /usr/local/bin/icestore-init /usr/local/bin/teampass-svc /usr/local/lib/icestore/credentials.sh

LABEL org.opencontainers.image.title="teampass" \
      org.opencontainers.image.description="TeamPass with MariaDB inside and a per-install database password" \
      org.opencontainers.image.source="https://github.com/HSinghHira/IceStore"

EXPOSE 80
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD wget --no-verbose --tries=1 --spider http://127.0.0.1/health || exit 1

ENTRYPOINT ["/usr/local/bin/icestore-init"]
CMD []
